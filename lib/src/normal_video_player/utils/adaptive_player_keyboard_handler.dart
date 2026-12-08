import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'video_player_web_safe.dart';

/// Keyboard shortcut handler for normal adaptive video player.
class AdaptivePlayerKeyboardHandler {
  final VideoPlayerController controller;
  final bool isLive;
  final bool isFullScreen;
  final VoidCallback onTogglePlay;
  final void Function(int direction) onSeek;

  /// Told where the video was sent, so the seek can be reported.
  final void Function(Duration target, int direction)? onSeeked;
  final Duration skipDuration;
  final void Function(double volume) onVolumeChanged;
  final VoidCallback? onEnterFullscreen;
  final VoidCallback? onExitFullscreen;
  final TextDirection textDirection;

  const AdaptivePlayerKeyboardHandler({
    required this.controller,
    required this.isLive,
    required this.isFullScreen,
    required this.onTogglePlay,
    required this.onSeek,
    required this.onVolumeChanged,
    this.onEnterFullscreen,
    this.onExitFullscreen,
    this.textDirection = TextDirection.ltr,
    this.onSeeked,
    this.skipDuration = const Duration(seconds: 10),
  });

  KeyEventResult handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;

    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.space || key == LogicalKeyboardKey.keyK) {
      onTogglePlay();
      return KeyEventResult.handled;
    } else if (key == LogicalKeyboardKey.arrowLeft ||
        key == LogicalKeyboardKey.keyJ) {
      if (!isLive) _seek(towardStart: textDirection != TextDirection.rtl);
      return KeyEventResult.handled;
    } else if (key == LogicalKeyboardKey.arrowRight ||
        key == LogicalKeyboardKey.keyL) {
      if (!isLive) _seek(towardStart: textDirection == TextDirection.rtl);
      return KeyEventResult.handled;
    } else if (key == LogicalKeyboardKey.arrowUp) {
      final newVol = (controller.value.volume + 0.1).clamp(0.0, 1.0);
      controller.setVolume(newVol);
      onVolumeChanged(newVol);
      return KeyEventResult.handled;
    } else if (key == LogicalKeyboardKey.arrowDown) {
      final newVol = (controller.value.volume - 0.1).clamp(0.0, 1.0);
      controller.setVolume(newVol);
      onVolumeChanged(newVol);
      return KeyEventResult.handled;
    } else if (key == LogicalKeyboardKey.keyM) {
      final isMuted = controller.value.volume == 0;
      final newVol = isMuted ? 1.0 : 0.0;
      controller.setVolume(newVol);
      onVolumeChanged(newVol);
      return KeyEventResult.handled;
    } else if (key == LogicalKeyboardKey.keyF) {
      if (isFullScreen) {
        onExitFullscreen?.call();
      } else {
        onEnterFullscreen?.call();
      }
      return KeyEventResult.handled;
    } else if (key == LogicalKeyboardKey.escape) {
      if (onExitFullscreen != null) {
        onExitFullscreen?.call();
        return KeyEventResult.handled;
      }
    }

    return KeyEventResult.ignored;
  }

  /// Left seeks toward the left end of the timeline, right toward the right end.
  /// In Arabic the start is on the right, so those keys swap.
  void _seek({required bool towardStart}) {
    final duration = controller.value.duration;
    final offset = towardStart ? -skipDuration : skipDuration;
    var newPos = controller.value.position + offset;
    if (newPos > duration) newPos = duration;
    if (newPos.isNegative) newPos = Duration.zero;
    controller.seekTo(newPos);
    onSeek(towardStart ? -1 : 1);
    onSeeked?.call(newPos, towardStart ? -1 : 1);
  }
}
