import "dart:io";

import "package:desktop_updater/src/download.dart";
import "package:flutter_test/flutter_test.dart";
import "package:path/path.dart" as p;

void main() {
  test("downloadFile does not write outside the update directory", () async {
    final installDirectory = await Directory.systemTemp.createTemp("updater");
    addTearDown(() => installDirectory.delete(recursive: true));

    // The host is never contacted: the path is rejected first.
    await expectLater(
      downloadFile(
        "https://cdn.example.com/dist/1.2.3-windows",
        "../escaped.txt",
        installDirectory.path,
        null,
      ),
      throwsFormatException,
    );

    final escapedFile = File(p.join(installDirectory.path, "escaped.txt"));
    final updateDirectory = Directory(p.join(installDirectory.path, "update"));
    expect(escapedFile.existsSync(), false);
    expect(updateDirectory.existsSync(), false);
  });
}
