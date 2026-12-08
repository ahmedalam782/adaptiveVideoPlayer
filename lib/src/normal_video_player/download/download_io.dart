import 'dart:async';
import 'dart:io';

const bool downloadSupported = true;

Future<bool> savedFileExists(String path) => File(path).exists();

Future<void> deleteSavedFile(String path) async {
  final file = File(path);
  if (await file.exists()) await file.delete();
}

/// Writes [url] to [path]. It appears there only once complete, so a stopped
/// download is never mistaken for a video.
({Future<void> done, void Function() cancel}) startFileDownload(
  Uri url,
  Map<String, String>? headers,
  String path,
  void Function(double progress) onProgress,
) {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 30);
  var cancelled = false;

  Future<void> run() async {
    final part = File('$path.part');
    IOSink? sink;
    try {
      final request = await client.getUrl(url);
      headers?.forEach(request.headers.set);
      final response = await request.close();
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('Status ${response.statusCode}', uri: url);
      }
      await part.parent.create(recursive: true);
      sink = part.openWrite();
      final total = response.contentLength;
      var received = 0;
      await sink.addStream(
        response.map((bytes) {
          received += bytes.length;
          if (total > 0) onProgress(received / total);
          return bytes;
        }),
      );
      await sink.close();
      sink = null;
      if (cancelled || (total > 0 && received < total)) {
        throw const HttpException('Stopped before the end');
      }
      await part.rename(path);
    } catch (_) {
      await sink?.close().catchError((_) {});
      if (await part.exists()) await part.delete();
      rethrow;
    } finally {
      client.close(force: true);
    }
  }

  return (
    done: run(),
    cancel: () {
      cancelled = true;
      client.close(force: true);
    },
  );
}
