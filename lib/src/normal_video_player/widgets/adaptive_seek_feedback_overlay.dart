import 'package:material_ui/material_ui.dart';

import '../../youtube_player/models/youtube_player_config.dart';
import 'seek_feedback_icon.dart';

/// Visual feedback overlay displayed when seeking via double tap or keyboard (+10s, +20s, +30s, etc.).
class AdaptiveSeekFeedbackOverlay extends StatelessWidget {
  final int seekDirection;
  final int seekSeconds;
  final PlayerStyleConfig? styling;
  final Color? fallbackColor;

  /// True when the controls are mirrored, so forward sits on the left.
  final bool mirrored;

  const AdaptiveSeekFeedbackOverlay({
    super.key,
    required this.seekDirection,
    this.seekSeconds = 10,
    this.styling,
    this.fallbackColor,
    this.mirrored = false,
  });

  @override
  Widget build(BuildContext context) {
    if (seekDirection == 0) return const SizedBox.shrink();

    final isForward = seekDirection == 1;
    final textColor = styling?.textColor ?? Colors.white;
    final iconColor = styling?.iconColor ?? Colors.white;

    final onRight = isForward != mirrored;
    const curve = Radius.elliptical(90, 220);

    return Positioned.fill(
      child: IgnorePointer(
        child: Align(
          alignment: onRight ? Alignment.centerRight : Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: 0.38,
            heightFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.horizontal(
                  left: onRight ? curve : Radius.zero,
                  right: onRight ? Radius.zero : curve,
                ),
              ),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SeekFeedbackIcon(
                        isForward: isForward,
                        iconColor: iconColor,
                        configuredIcon: isForward
                            ? styling?.icons.skipForwardIcon
                            : styling?.icons.skipBackwardIcon,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$seekSeconds',
                        textDirection: TextDirection.ltr,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
