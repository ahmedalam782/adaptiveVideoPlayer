import 'package:material_ui/material_ui.dart';

import '../../youtube_player/models/youtube_player_config.dart';
import 'adaptive_controls_layer.dart';
import '../../core/utils/content_direction.dart';

/// Subtitle display overlay positioned at the bottom of the player.
class AdaptiveSubtitleLayer extends StatelessWidget {
  final String subtitleText;
  final bool showControls;
  final bool controlsVisible;
  final bool isFullScreen;
  final SubtitleBuilder? subtitleBuilder;
  final PlayerStyleConfig? styling;
  final double? controlsBottomInset;

  /// Used instead of the usual position while something else sits at the bottom.
  final double? bottomOverride;

  /// A short phone player with its controls showing: the text is drawn smaller
  /// so it fits between the bottom bar and the centre buttons.
  final bool compact;

  /// A picture-in-picture sized player: the text is scaled down with it so it
  /// does not cover the picture.
  final bool tiny;

  const AdaptiveSubtitleLayer({
    super.key,
    required this.subtitleText,
    required this.showControls,
    required this.controlsVisible,
    required this.isFullScreen,
    this.subtitleBuilder,
    this.styling,
    this.controlsBottomInset,
    this.bottomOverride,
    this.compact = false,
    this.tiny = false,
  });

  double get _fontSize {
    if (tiny) return 9;
    if (compact) return 12;
    return isFullScreen ? 20 : 16;
  }

  @override
  Widget build(BuildContext context) {
    if (subtitleText.isEmpty) return const SizedBox.shrink();

    return Positioned(
      left: tiny ? 6 : 20,
      right: tiny ? 6 : 20,
      bottom: tiny
          ? 4.0
          : bottomOverride != null
          ? bottomOverride!
          : showControls && controlsVisible
          ? (controlsBottomInset ??
                (styling?.bottomBarLayout == BottomBarLayout.inline
                    ? 96.0
                    : 96.0))
          : 20.0,
      child: subtitleBuilder != null
          ? subtitleBuilder!(context, subtitleText)
          : Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: tiny ? 6 : (compact ? 10 : 16),
                  vertical: tiny ? 1 : (compact ? 2 : 8),
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  subtitleText,
                  textAlign: TextAlign.center,
                  textDirection: contentDirection(subtitleText),
                  style:
                      styling?.settingItemTextStyle?.copyWith(
                        fontSize: _fontSize,
                      ) ??
                      TextStyle(color: Colors.white, fontSize: _fontSize),
                ),
              ),
            ),
    );
  }
}
