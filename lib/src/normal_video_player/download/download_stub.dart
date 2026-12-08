/// A browser cannot keep a video for later, so there is no downloading.
const bool downloadSupported = false;

Future<bool> savedFileExists(String path) async => false;

Future<void> deleteSavedFile(String path) async {}

({Future<void> done, void Function() cancel}) startFileDownload(
  Uri url,
  Map<String, String>? headers,
  String path,
  void Function(double progress) onProgress,
) => (done: Future.error(UnsupportedError('download')), cancel: () {});
