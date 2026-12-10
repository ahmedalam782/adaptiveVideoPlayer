import 'dart:developer';

import 'package:flutter/foundation.dart';

import '../utils/video_format_hint.dart';
import 'download_stub.dart' if (dart.library.io) 'download_io.dart';

enum DownloadStatus { idle, running, done, failed }

/// One video kept for watching without a connection. MP4 and other single
/// files only, not HLS or DASH, and not in a browser.
///
/// Keep the object and give it to [VideoConfig.download], to
/// `AdaptiveDownloadList`, or both. Play the saved file with
/// `VideoConfig(videoUrl: download.path!, isFile: true)`.
class VideoDownload extends ChangeNotifier {
  VideoDownload({
    required this.url,
    required this.savePath,
    this.title,
    this.headers,
    this.onDone,
  }) {
    restore();
  }

  final String url;

  /// Where the file goes, such as a folder from `path_provider`.
  final Future<String> Function() savePath;

  final String? title;
  final Map<String, String>? headers;

  /// The file is complete.
  final void Function(String path)? onDone;

  DownloadStatus _status = DownloadStatus.idle;
  double _progress = 0;
  String? _path;
  void Function()? _cancel;
  bool _disposed = false;

  DownloadStatus get status => _status;

  /// From 0 to 1. Stays 0 when the server does not say how big the file is.
  double get progress => _progress;

  /// The saved file, once [status] is done.
  String? get path => _path;

  /// Whether this link can be saved on this device at all.
  bool get isSupported =>
      downloadSupported &&
      url.startsWith('http') &&
      videoFormatHint(url) == null;

  /// Finds a file saved on an earlier run.
  Future<void> restore() async {
    if (!isSupported) return;
    try {
      final target = await savePath();
      if (_status == DownloadStatus.idle && await savedFileExists(target)) {
        _path = target;
        _set(DownloadStatus.done);
      }
    } catch (error) {
      log('Looking for a saved video failed: $error');
    }
  }

  Future<void> start() async {
    if (!isSupported ||
        _status == DownloadStatus.running ||
        _status == DownloadStatus.done) {
      return;
    }
    _progress = 0;
    _set(DownloadStatus.running);
    var stopped = false;
    _cancel = () => stopped = true;
    try {
      final target = await savePath();
      if (stopped) return;
      final job = startFileDownload(Uri.parse(url), headers, target, (value) {
        // A hundred updates are plenty for a bar and a percentage.
        if ((value * 100).floor() == (_progress * 100).floor()) return;
        _progress = value;
        _notify();
      });
      _cancel = () {
        stopped = true;
        job.cancel();
      };
      await job.done;
      _path = target;
      _set(DownloadStatus.done);
      onDone?.call(target);
    } catch (error) {
      if (stopped) return;
      log('Download failed: $error');
      _set(DownloadStatus.failed);
    }
  }

  void cancel() {
    if (_status != DownloadStatus.running) return;
    _cancel?.call();
    _set(DownloadStatus.idle);
  }

  /// Deletes the saved file.
  Future<void> remove() async {
    final saved = _path;
    if (saved == null) return;
    await deleteSavedFile(saved);
    _path = null;
    _set(DownloadStatus.idle);
  }

  void _set(DownloadStatus next) {
    _status = next;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _cancel?.call();
    _disposed = true;
    super.dispose();
  }
}
