import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/video_config.dart';
import '../utils/video_player_web_safe.dart';

/// What one viewing of a video is doing, apart from how it is drawn: asking to
/// resume, showing a cue, locked after the free preview, or finished.
///
/// It listens to the video itself, so the rules hold inline, in fullscreen and
/// in the mini player.
class WatchSession extends ChangeNotifier {
  WatchSession(this.config) {
    reset(startAt: config.startAt);
  }

  VideoConfig config;

  /// Set by the player: a live stream has no position to resume or report.
  bool isLive = false;

  VideoPlayerController? _controller;
  VideoPlayerController? _replaced;

  /// Where the viewer stopped, while they have not answered yet.
  Duration? resumeAt;
  VideoCue? cue;
  bool locked = false;
  bool ended = false;

  /// The viewer tapped the end screen away to use the controls.
  bool endDismissed = false;
  bool introVisible = false;

  /// False until the video first plays, so the poster stays up.
  bool started = false;

  final Set<Duration> _shownCues = {};
  Duration _last = Duration.zero;
  int _reportedSecond = -1;
  bool _completed = false;

  /// The video must not play while a question is on screen.
  bool get holding => resumeAt != null || cue != null || locked;

  /// Starts over for a different video. It does not notify, because it is
  /// called while the player is already rebuilding.
  void reset({Duration? startAt}) {
    _controller?.removeListener(_update);
    _replaced = _controller;
    _controller = null;
    resumeAt =
        config.askBeforeResume && (startAt ?? Duration.zero) > Duration.zero
        ? startAt
        : null;
    cue = null;
    locked = false;
    ended = false;
    endDismissed = false;
    introVisible = false;
    started = false;
    _shownCues.clear();
    _last = Duration.zero;
    _reportedSecond = -1;
    _completed = false;
  }

  void watch(VideoPlayerController controller) {
    if (identical(controller, _controller) ||
        identical(controller, _replaced)) {
      return;
    }
    _controller?.removeListener(_update);
    _controller = controller;
    controller.addListener(_update);
    // A paused video may stay silent, so its state is read once now. Later,
    // because this is called while the player builds.
    scheduleMicrotask(_update);
  }

  /// Call after [config] changes, so a bought video unlocks.
  void configChanged() {
    final until = config.preview?.until;
    if (locked && (until == null || until > _last)) {
      locked = false;
      notifyListeners();
      _controller?.play();
    }
  }

  void _update() {
    final controller = _controller;
    if (controller == null) return;
    final value = controller.value;
    if (!value.isInitialized) return;

    final before = (resumeAt, cue, locked, ended, introVisible, started);
    final position = value.position;
    final duration = value.duration;
    final seekable = !isLive && duration > Duration.zero;

    // A saved position at or past the end has nothing left to resume.
    final saved = resumeAt;
    if (saved != null &&
        duration > Duration.zero &&
        saved >= duration - const Duration(seconds: 2)) {
      resumeAt = null;
    }

    if (seekable) {
      _checkPreview(controller, position);
      _checkCues(position);
    }
    if (value.isPlaying || position > Duration.zero) started = true;
    introVisible = seekable && (config.skipIntro?.contains(position) ?? false);
    _last = position;

    if (holding) {
      if (value.isPlaying) controller.pause();
    } else if (seekable) {
      _report(position, duration);
    }
    ended = seekable && !locked && position >= duration && !value.isPlaying;
    if (!ended) endDismissed = false;

    if (before != (resumeAt, cue, locked, ended, introVisible, started)) {
      notifyListeners();
    }
  }

  void _checkPreview(VideoPlayerController controller, Duration position) {
    final until = config.preview?.until;
    if (until == null || position < until) return;
    locked = true;
    // A jump past the free part goes back to its edge.
    if (position > until + const Duration(seconds: 1)) {
      controller.seekTo(until);
    }
  }

  /// A cue opens when playback runs over it, not when the viewer jumps past.
  void _checkCues(Duration position) {
    if (cue != null || position - _last > const Duration(seconds: 3)) return;
    for (final next in config.cues ?? const <VideoCue>[]) {
      if (_last < next.at && position >= next.at && _shownCues.add(next.at)) {
        cue = next;
        return;
      }
    }
  }

  void _report(Duration position, Duration duration) {
    if (position.inSeconds != _reportedSecond) {
      _reportedSecond = position.inSeconds;
      config.onProgress?.call(position, duration);
    }
    if (position >= duration) {
      if (!_completed) {
        _completed = true;
        config.onCompleted?.call();
      }
    } else if (position < duration - const Duration(seconds: 1)) {
      _completed = false;
    }
  }

  /// The viewer's answer to the resume question.
  Future<void> resume({required bool fromSavedPosition}) async {
    final saved = resumeAt;
    final controller = _controller;
    if (saved == null || controller == null) return;
    resumeAt = null;
    notifyListeners();
    if (fromSavedPosition) {
      _last = saved;
      await controller.seekTo(saved);
    }
    await controller.play();
  }

  void closeCue() {
    if (cue == null) return;
    cue = null;
    notifyListeners();
    _controller?.play();
  }

  Future<void> skipIntro() async {
    final end = config.skipIntro?.end;
    if (end != null) await _controller?.seekTo(end);
  }

  void dismissEnd() {
    endDismissed = true;
    notifyListeners();
  }

  Future<void> replay() async {
    ended = false;
    notifyListeners();
    await _controller?.seekTo(Duration.zero);
    await _controller?.play();
  }
}
