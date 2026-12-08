import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/contracts/i_playback_controls.dart';
import '../../core/contracts/i_volume_controls.dart';
import '../utils/video_player_web_safe.dart';

/// Drives a player from your own buttons, and tells you when it changes.
///
/// Pass it as `VideoConfig(controller: ...)`. Calls made before the video has
/// loaded do nothing. Direct videos only, not YouTube.
///
/// ```dart
/// final player = AdaptivePlayerController();
/// player.pause();
/// player.seekTo(const Duration(minutes: 2));
/// ```
class AdaptivePlayerController extends ChangeNotifier
    implements IPlaybackControls, IVolumeControls {
  VideoPlayerController? _video;
  AsyncCallback? _pause;
  double _volume = 1;
  bool _disposed = false;

  /// Whether a loaded video is listening.
  bool get isReady => _video?.value.isInitialized ?? false;
  bool get isPlaying => _video?.value.isPlaying ?? false;
  bool get isMuted => _video?.value.volume == 0;
  Duration get position => _video?.value.position ?? Duration.zero;
  Duration get duration => _video?.value.duration ?? Duration.zero;
  double get speed => _video?.value.playbackSpeed ?? 1;

  @override
  Future<void> play() async => _video?.play();

  @override
  Future<void> pause() async => _pause?.call();

  @override
  Future<void> seekTo(Duration position) async => _video?.seekTo(position);

  @override
  Future<void> setPlaybackSpeed(double speed) async =>
      _video?.setPlaybackSpeed(speed);

  /// The same as [setPlaybackSpeed].
  Future<void> setSpeed(double speed) => setPlaybackSpeed(speed);

  @override
  Future<void> setVolume(double volume) async => _video?.setVolume(volume);

  @override
  Future<void> setMute(bool mute) async {
    final video = _video;
    if (video == null) return;
    if (video.value.volume > 0) _volume = video.value.volume;
    await video.setVolume(mute ? 0 : _volume);
  }

  Future<void> mute() => setMute(true);

  Future<void> unmute() => setMute(false);

  @override
  Future<void> toggleMute() => setMute(!isMuted);

  /// Used by the player.
  void attach(VideoPlayerController video, {required AsyncCallback pause}) {
    _pause = pause;
    if (identical(video, _video)) return;
    _video?.removeListener(_changed);
    _video = video..addListener(_changed);
    // Later, because the player may be building right now.
    scheduleMicrotask(_changed);
  }

  /// Used by the player.
  void detach() {
    _video?.removeListener(_changed);
    _video = null;
    _pause = null;
  }

  void _changed() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    detach();
    _disposed = true;
    super.dispose();
  }
}
