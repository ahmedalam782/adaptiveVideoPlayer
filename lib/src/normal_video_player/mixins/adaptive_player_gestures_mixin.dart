import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/player_events.dart';
import '../adaptive_controls.dart';

/// Mixin handling user gestures (Double-tap seek feedback, Hold-to-2x speed, Volume HUD)
/// for [BaseAdaptiveVideoPlayer].
mixin AdaptivePlayerGesturesMixin on State<BaseAdaptiveVideoPlayer> {
  // Seek feedback state
  int seekDirection = 0; // -1 for backward, 1 for forward, 0 for none
  int seekSeconds = 10;
  Timer? seekResetTimer;

  // Volume feedback state
  double? feedbackVolume;
  Timer? volumeFeedbackTimer;

  // Hold-to-2x speed state
  /// Videos being held at 2x, so that is not reported as a speed change.
  static final Expando<bool> heldAt2x = Expando<bool>();
  bool isHold2xActive = false;
  double previousPlaybackSpeed = 1.0;

  /// Reports a skip made with the keyboard or a double tap, in the same shape
  /// as the skip buttons.
  void reportSkip(Duration target, int direction) {
    widget.onAnalyticsEvent?.call(PlayerEvents.videoSeek, {
      PlayerEvents.paramToPosition: target.inSeconds,
      'direction': direction * 10,
    });
  }

  void triggerSeekFeedback(int direction, VoidCallback onRestartHideTimer) {
    if (!mounted) return;
    seekResetTimer?.cancel();
    final skipSec = widget.visibility?.skipDuration.inSeconds ?? 10;
    setState(() {
      if (seekDirection == direction) {
        seekSeconds += skipSec;
      } else {
        seekDirection = direction;
        seekSeconds = skipSec;
      }
    });
    onRestartHideTimer();
    seekResetTimer = Timer(const Duration(milliseconds: 900), () {
      if (mounted) {
        setState(() {
          seekDirection = 0;
          seekSeconds = widget.visibility?.skipDuration.inSeconds ?? 10;
        });
      }
    });
  }

  void showVolumeFeedback(double volume) {
    if (!(widget.visibility?.showVolumeFeedback ?? true)) return;
    volumeFeedbackTimer?.cancel();
    setState(() {
      feedbackVolume = volume;
    });
    final timeout =
        widget.visibility?.volumeFeedbackTimeout ??
        const Duration(milliseconds: 1200);
    volumeFeedbackTimer = Timer(timeout, () {
      if (mounted) setState(() => feedbackVolume = null);
    });
  }

  void handleDoubleTap(
    TapDownDetails details,
    VoidCallback onRestartHideTimer,
  ) {
    final allowDoubleClickFullscreen =
        widget.visibility?.doubleClickToggleFullscreen ?? true;

    final isMouse =
        details.kind == PointerDeviceKind.mouse ||
        details.kind == PointerDeviceKind.trackpad ||
        (details.kind != PointerDeviceKind.touch &&
            details.kind != PointerDeviceKind.stylus &&
            (kIsWeb ||
                defaultTargetPlatform == TargetPlatform.windows ||
                defaultTargetPlatform == TargetPlatform.macOS ||
                defaultTargetPlatform == TargetPlatform.linux));

    // When clicking two times with a mouse (like on standard video websites),
    // toggle fullscreen directly.
    if (allowDoubleClickFullscreen && isMouse) {
      if (widget.isFullScreen) {
        widget.onExitFullscreen?.call();
      } else {
        widget.onEnterFullscreen?.call();
      }
      return;
    }

    if (widget.isLive) return;
    if (!(widget.visibility?.showSkipButtons ?? true)) return;

    final playerWidth =
        (context.findRenderObject() as RenderBox?)?.size.width ??
        MediaQuery.sizeOf(context).width;
    // Follows the control bar: left to right unless the developer mirrors it.
    final isRtl =
        (widget.playback?.mirrorProgressBarInRtl ?? false) &&
        (widget.messages?.resolveTextDirection(context) ??
                Directionality.of(context)) ==
            TextDirection.rtl;
    final tappedRightHalf = details.localPosition.dx > playerWidth / 2;
    final isForward = isRtl ? !tappedRightHalf : tappedRightHalf;
    final currentPosition = widget.controller.value.position;
    final wasPlaying = widget.controller.value.isPlaying;
    final duration = widget.controller.value.duration;
    final skipDuration =
        widget.visibility?.skipDuration ?? const Duration(seconds: 10);

    if (widget.visibility?.showSeekFeedback ?? true) {
      triggerSeekFeedback(isForward ? 1 : -1, onRestartHideTimer);
    }
    var newPosition = isForward
        ? currentPosition + skipDuration
        : currentPosition - skipDuration;
    if (newPosition > duration) newPosition = duration;
    if (newPosition.isNegative) newPosition = Duration.zero;
    widget.controller.seekTo(newPosition);
    reportSkip(newPosition, isForward ? 1 : -1);

    if (wasPlaying) {
      widget.controller.play();
    }
  }

  void handleLongPressStart(LongPressStartDetails details) {
    if (widget.isLive) return;
    if (!(widget.visibility?.showHoldToSpeed ?? true)) return;
    previousPlaybackSpeed = widget.controller.value.playbackSpeed;
    setState(() => isHold2xActive = true);
    heldAt2x[widget.controller] = true;
    widget.controller.setPlaybackSpeed(2.0);
    widget.onAnalyticsEvent?.call('playback_speed_hold_start', {'speed': 2.0});
  }

  void handleLongPressEnd(LongPressEndDetails details) {
    stopHold2xSpeed();
  }

  void stopHold2xSpeed() {
    if (!isHold2xActive) return;
    setState(() => isHold2xActive = false);
    widget.controller.setPlaybackSpeed(previousPlaybackSpeed);
    heldAt2x[widget.controller] = false;
    widget.onAnalyticsEvent?.call('playback_speed_hold_end', {
      'speed': previousPlaybackSpeed,
    });
  }

  void disposeGesturesTimers() {
    seekResetTimer?.cancel();
    volumeFeedbackTimer?.cancel();
  }
}
