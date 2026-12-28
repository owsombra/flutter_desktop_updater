import "package:path/path.dart" as p;

/// Parses the update folder URL that app-archive.json announces.
///
/// app-archive.json is fetched over the network, so its `url` is not trusted.
/// Throws a [FormatException] unless [folderUrl] is an https URL on the same
/// host and port as [appArchiveUrl].
Uri parseUpdateFolderUrl(String folderUrl, {required String appArchiveUrl}) {
  final archiveUri = Uri.parse(appArchiveUrl);
  final folderUri = Uri.tryParse(folderUrl);

  if (folderUri == null ||
      folderUri.scheme != "https" ||
      folderUri.host.isEmpty ||
      folderUri.host != archiveUri.host ||
      folderUri.port != archiveUri.port) {
    throw FormatException("Update folder URL is not allowed.", folderUrl);
  }
  return folderUri;
}

/// Returns where [filePath], a `path` of hashes.json, is saved inside
/// [updateDirectory].
///
/// hashes.json is fetched over the network, so its paths are not trusted.
/// Throws a [FormatException] if the file would be written outside
/// [updateDirectory]: an absolute path, a path with a `..` segment, or on
/// Windows a path with a `:` (a drive or an alternate data stream).
///
/// [context] is for tests. It defaults to the path style of the platform.
String resolveUpdateFilePath(
  String updateDirectory,
  String filePath, {
  p.Context? context,
}) {
  final pathContext = context ?? p.context;
  final segments = filePath.split(RegExp(r"[/\\]"));
  final savePath = pathContext.normalize(
    pathContext.join(updateDirectory, filePath),
  );

  if (filePath.isEmpty ||
      pathContext.isAbsolute(filePath) ||
      segments.contains("..") ||
      (pathContext.style == p.Style.windows && filePath.contains(":")) ||
      !pathContext.isWithin(updateDirectory, savePath)) {
    throw FormatException("Update file path is not allowed.", filePath);
  }
  return savePath;
}
