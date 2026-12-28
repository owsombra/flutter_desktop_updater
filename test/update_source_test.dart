import "package:desktop_updater/src/update_source.dart";
import "package:flutter_test/flutter_test.dart";
import "package:path/path.dart" as p;

void main() {
  group("parseUpdateFolderUrl", () {
    const appArchiveUrl = "https://cdn.example.com/dist/app-archive.json";

    Uri parse(String folderUrl) =>
        parseUpdateFolderUrl(folderUrl, appArchiveUrl: appArchiveUrl);

    test("accepts an https folder on the app archive host", () {
      expect(
        parse("https://cdn.example.com/dist/1.2.3%2B45-windows").toString(),
        "https://cdn.example.com/dist/1.2.3%2B45-windows",
      );
      expect(parse("https://CDN.Example.com:443/dist").host, "cdn.example.com");
    });

    test("rejects a folder that is not https", () {
      expect(
        () => parse("http://cdn.example.com/dist"),
        throwsFormatException,
      );
      expect(() => parse("//cdn.example.com/dist"), throwsFormatException);
      expect(() => parse("dist/1.2.3-windows"), throwsFormatException);
      expect(() => parse(""), throwsFormatException);
    });

    test("rejects a folder on another host or port", () {
      for (final url in [
        "https://evil.example.org/dist",
        "https://cdn.example.com.evil.example.org/dist",
        "https://cdn.example.com@evil.example.org/dist",
        r"https://evil.example.org\@cdn.example.com/dist",
        "https://cdn.example.com:8443/dist",
        "https:/cdn.example.com/dist",
      ]) {
        expect(() => parse(url), throwsFormatException, reason: url);
      }
    });

    test("rejects a URL that cannot be parsed", () {
      expect(
        () => parse(" https://cdn.example.com/dist"),
        throwsFormatException,
      );
    });
  });

  group("resolveUpdateFilePath on Windows paths", () {
    final windows = p.Context(style: p.Style.windows, current: r"C:\cwd");
    const updateDirectory = r"C:\app\update";

    String resolve(String filePath) =>
        resolveUpdateFilePath(updateDirectory, filePath, context: windows);

    test("returns a path inside the update directory", () {
      expect(resolve("app.exe"), r"C:\app\update\app.exe");
      expect(resolve(r"data\app.so"), r"C:\app\update\data\app.so");
      expect(
        resolve("data/flutter_assets/a.json"),
        r"C:\app\update\data\flutter_assets\a.json",
      );
    });

    test("rejects a path that leaves the update directory", () {
      for (final filePath in [
        r"..\app.exe",
        "../app.exe",
        r"data\..\..\app.exe",
        r"data\..\app.exe",
        "..",
        "",
      ]) {
        expect(
          () => resolve(filePath),
          throwsFormatException,
          reason: filePath,
        );
      }
    });

    test("rejects an absolute path", () {
      for (final filePath in [
        r"C:\Users\Public\evil.exe",
        r"\evil.exe",
        "/evil.exe",
        r"\\server\share\evil.exe",
      ]) {
        expect(
          () => resolve(filePath),
          throwsFormatException,
          reason: filePath,
        );
      }
    });

    test("rejects a drive or an alternate data stream", () {
      for (final filePath in ["D:evil.exe", "C:evil.exe", "app.exe:stream"]) {
        expect(
          () => resolve(filePath),
          throwsFormatException,
          reason: filePath,
        );
      }
    });
  });

  group("resolveUpdateFilePath on POSIX paths", () {
    final posix = p.Context(style: p.Style.posix, current: "/cwd");
    const updateDirectory = "/opt/app/update";

    String resolve(String filePath) =>
        resolveUpdateFilePath(updateDirectory, filePath, context: posix);

    test("returns a path inside the update directory", () {
      expect(resolve("lib/libapp.so"), "/opt/app/update/lib/libapp.so");
      expect(resolve("a:b.txt"), "/opt/app/update/a:b.txt");
    });

    test("rejects a path that leaves the update directory", () {
      for (final filePath in ["../x", "lib/../../x", "/etc/passwd", ""]) {
        expect(
          () => resolve(filePath),
          throwsFormatException,
          reason: filePath,
        );
      }
    });
  });

  test("resolveUpdateFilePath uses the platform path style by default", () {
    final updateDirectory = p.join(p.current, "update");
    expect(
      resolveUpdateFilePath(updateDirectory, "data/app.so"),
      p.join(updateDirectory, "data", "app.so"),
    );
    expect(
      () => resolveUpdateFilePath(updateDirectory, "../app.so"),
      throwsFormatException,
    );
  });
}
