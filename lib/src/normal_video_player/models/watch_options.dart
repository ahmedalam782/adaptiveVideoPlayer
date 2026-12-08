import 'package:flutter/widgets.dart';

/// A button of your own, such as download or share. It sits on the control bar,
/// and inside the settings menu on a phone.
class PlayerButton {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const PlayerButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });
}

/// A part the viewer can jump over, usually the intro.
class SkipRange {
  final Duration start;
  final Duration end;

  const SkipRange(this.start, this.end);

  bool contains(Duration position) => position >= start && position < end;
}

/// Your own content at a time in the video, such as a question. The video
/// pauses until you call `resume`.
class VideoCue {
  final Duration at;
  final Widget Function(BuildContext context, VoidCallback resume) builder;

  const VideoCue({required this.at, required this.builder});
}

/// Faint text over the video, usually the viewer's email or number.
class VideoWatermark {
  final String text;

  /// Changes place every few seconds, so it is harder to crop out.
  final bool moving;

  const VideoWatermark(this.text, {this.moving = true});
}

/// The part anyone may watch. At [until] the video locks.
///
/// To unlock, rebuild the player with `preview: null`.
class FreePreview {
  final Duration until;

  /// Opens your payment screen. The lock screen has no button without it.
  final VoidCallback? onLocked;

  const FreePreview({required this.until, this.onLocked});
}
