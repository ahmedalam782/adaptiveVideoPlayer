import 'dart:async';
import 'dart:developer';

import 'package:flutter/foundation.dart';

import '../normal_video_player/utils/video_format_hint.dart';
import '../normal_video_player/utils/video_player_web_safe.dart';
import 'feed_models.dart';

/// One loaded video of a feed, looping, and able to retry.
class FeedClip extends ChangeNotifier {
  FeedClip(this.video, {this.loop = true}) {
    _load();
  }

  final ReelVideo video;
  final bool loop;

  VideoPlayerController? _controller;
  bool failed = false;
  bool _disposed = false;
  bool _wanted = false;
  bool _muted = false;
  bool _started = false;
  bool _restarted = false;

  /// The player, once it is ready to be drawn.
  VideoPlayerController? get controller =>
      (_controller?.value.isInitialized ?? false) ? _controller : null;

  Future<void> _load() async {
    final next = VideoPlayerController.networkUrl(
      Uri.parse(video.url),
      httpHeaders: video.headers,
      formatHint: videoFormatHint(video.url),
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    );
    _controller = next;
    try {
      // Windows and Linux never report a link they cannot open.
      await next.initialize().timeout(const Duration(seconds: 30));
      if (_disposed || _controller != next) return;
      await next.setLooping(loop);
      next.addListener(_watch);
      await _apply();
    } catch (error) {
      log('Feed video failed: $error');
      if (_disposed || _controller != next) return;
      failed = true;
    }
    if (!_disposed) notifyListeners();
  }

  void _watch() {
    final value = _controller?.value;
    if (value == null) return;
    if (!failed && value.hasError) {
      failed = true;
      notifyListeners();
      return;
    }
    // A browser pauses a video whose element moves in the page, which happens
    // when the viewer comes back to a clip. Start it again, once.
    if (value.isPlaying) {
      _started = true;
    } else if (kIsWeb &&
        _wanted &&
        _started &&
        !_restarted &&
        !value.isBuffering &&
        value.position < value.duration) {
      _restarted = true;
      scheduleMicrotask(_apply);
    }
  }

  Future<void> retry() async {
    final old = _controller;
    failed = false;
    _controller = null;
    notifyListeners();
    await old?.dispose();
    if (!_disposed) await _load();
  }

  /// Whether it should be running, and with sound or not. Safe to call before
  /// the video is ready.
  Future<void> run(bool playing, {required bool muted}) {
    _wanted = playing;
    _started = false;
    _restarted = false;
    _muted = muted;
    return _apply();
  }

  Future<void> _apply() async {
    final video = controller;
    if (video == null || _disposed) return;
    await video.setVolume(_muted ? 0 : 1);
    if (!_wanted) return video.pause();
    try {
      await video.play();
    } catch (_) {
      // A browser blocks sound before the first tap.
      await video.setVolume(0);
      await video.play();
    }
  }

  Future<void> rewind() async => controller?.seekTo(Duration.zero);

  @override
  void dispose() {
    _disposed = true;
    _controller?.dispose();
    super.dispose();
  }
}

/// The clips near the one on screen. The rest are released, so a long feed
/// does not fill the memory.
class FeedClipPool {
  final Map<int, FeedClip> _clips = {};

  FeedClip? operator [](int index) => _clips[index];

  /// Keeps [current] and its neighbours within [around], and releases others.
  void keep(
    int current,
    int length,
    ReelVideo Function(int index) videoAt, {
    int around = 1,
    bool loop = true,
  }) {
    final wanted = {
      for (var i = current - around; i <= current + around; i++)
        if (i >= 0 && i < length) i,
    };
    _clips.removeWhere((index, clip) {
      final stale =
          !wanted.contains(index) || clip.video.url != videoAt(index).url;
      if (stale) clip.dispose();
      return stale;
    });
    for (final index in wanted) {
      _clips[index] ??= FeedClip(videoAt(index), loop: loop);
    }
  }

  void dispose() {
    for (final clip in _clips.values) {
      clip.dispose();
    }
    _clips.clear();
  }
}
