import 'package:material_ui/material_ui.dart';

import '../../core/constants/player_events.dart';
import '../../core/constants/player_strings.dart';
import '../../youtube_player/models/youtube_player_config.dart';
import '../models/video_config.dart';
import 'adaptive_player_settings_sheet.dart';
import 'player_menu.dart';

/// Settings button widget for the adaptive player bottom bar.
class AdaptiveSettingsButton extends StatelessWidget {
  final bool isFullScreen;
  final PlayerStyleConfig? styling;
  final PlayerTextConfig? messages;
  final List<VideoQuality>? qualities;
  final VideoQuality? currentQuality;
  final ValueChanged<VideoQuality>? onQualitySelected;
  final List<SubtitleTrack>? subtitles;
  final SubtitleTrack? currentSubtitleTrack;
  final ValueChanged<SubtitleTrack?>? onSubtitleSelected;
  final void Function(String event, Map<String, dynamic> data)?
  onAnalyticsEvent;
  final VoidCallback? onPressed;

  const AdaptiveSettingsButton({
    super.key,
    this.isFullScreen = false,
    this.styling,
    this.messages,
    this.qualities,
    this.currentQuality,
    this.onQualitySelected,
    this.subtitles,
    this.currentSubtitleTrack,
    this.onSubtitleSelected,
    this.onAnalyticsEvent,
    this.onPressed,
  });

  void _openSettings(BuildContext context) {
    onAnalyticsEvent?.call(PlayerEvents.settingsOpened, {});

    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Align(
        heightFactor: 1,
        child: PlayerMenuSheet(
          styling: styling,
          child: AdaptivePlayerSettingsSheet(
            styling: styling,
            messages: messages,
            qualities: qualities,
            currentQuality: currentQuality,
            onQualitySelected: onQualitySelected,
            subtitles: subtitles,
            currentSubtitleTrack: currentSubtitleTrack,
            onSubtitleSelected: onSubtitleSelected,
            onAnalyticsEvent: onAnalyticsEvent,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: messages?.playerSettingsText ?? PlayerStrings.playerSettings,
      waitDuration: const Duration(milliseconds: 500),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (onPressed != null) {
            onAnalyticsEvent?.call(PlayerEvents.settingsOpened, {});
            onPressed!();
          } else {
            _openSettings(context);
          }
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: PlayerIcon.resolve(
            context,
            icon: styling?.icons.settingsIcon,
            fallbackIcon: Icons.settings,
            defaultColor: styling?.iconColor ?? Colors.white,
            defaultSize: 20,
          ),
        ),
      ),
    );
  }
}
