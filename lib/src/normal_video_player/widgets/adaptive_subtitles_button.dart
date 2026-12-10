import 'package:material_ui/material_ui.dart';

import '../../core/widgets/player_tokens.dart';

import '../../core/constants/player_strings.dart';
import '../../youtube_player/models/player_icon_config.dart';
import '../../youtube_player/models/player_style_config.dart';
import '../../youtube_player/models/player_text_config.dart';
import '../models/subtitle_track.dart';

/// A quick-toggle button for enabling or disabling subtitles (CC).
class AdaptiveSubtitlesButton extends StatelessWidget {
  final List<SubtitleTrack>? subtitles;
  final SubtitleTrack? currentSubtitleTrack;
  final ValueChanged<SubtitleTrack?>? onSubtitleSelected;
  final VoidCallback? onSettingsPressed;
  final PlayerStyleConfig? styling;
  final PlayerTextConfig? messages;

  const AdaptiveSubtitlesButton({
    super.key,
    this.subtitles,
    this.currentSubtitleTrack,
    this.onSubtitleSelected,
    this.onSettingsPressed,
    this.styling,
    this.messages,
  });

  @override
  Widget build(BuildContext context) {
    final hasSubtitles = subtitles != null && subtitles!.isNotEmpty;
    final isSubtitlesActive = currentSubtitleTrack != null;

    return Tooltip(
      message: messages?.subtitlesText ?? PlayerStrings.subtitles,
      waitDuration: const Duration(milliseconds: 500),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: hasSubtitles
            ? () {
                if (isSubtitlesActive) {
                  onSubtitleSelected?.call(null);
                } else {
                  onSubtitleSelected?.call(subtitles!.first);
                }
              }
            : onSettingsPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: PlayerIcon.resolve(
            context,
            icon: styling?.icons.subtitlesIcon,
            fallbackIcon: Icons.closed_caption_outlined,
            defaultColor: isSubtitlesActive
                ? (styling?.progressBarPlayedColor ?? PlayerTokens.accent)
                : styling?.iconColor ?? Colors.white,
            defaultSize: 20,
          ),
        ),
      ),
    );
  }
}
