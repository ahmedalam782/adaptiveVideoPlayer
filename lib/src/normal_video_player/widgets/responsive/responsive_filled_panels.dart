import 'package:material_ui/material_ui.dart';

import '../../../youtube_player/models/youtube_player_config.dart';
import '../../models/video_config.dart';
import '../../utils/video_player_web_safe.dart';
import '../adaptive_audio_subtitles_popup.dart';
import '../adaptive_episodes_drawer.dart';
import '../adaptive_player_settings_sheet.dart';
import '../adaptive_speed_stepper_popup.dart';
import '../player_menu.dart';

/// The phone design's panels: menus at the bottom, episodes edge to edge.
///
/// A window, of any size, keeps the floating menus in the controls layer.
class ResponsiveFilledPanels extends StatelessWidget {
  final bool showAudioSubtitles;
  final bool showEpisodes;
  final bool showSpeed;
  final bool showSettings;
  final VideoPlayerController? controller;
  final List<AudioTrack>? audioTracks;
  final AudioTrack? currentAudioTrack;
  final ValueChanged<AudioTrack>? onAudioTrackSelected;
  final List<SubtitleTrack>? subtitles;
  final SubtitleTrack? currentSubtitleTrack;
  final ValueChanged<SubtitleTrack?>? onSubtitleSelected;
  final List<VideoEpisode>? episodes;
  final VideoEpisode? currentEpisode;
  final ValueChanged<VideoEpisode>? onEpisodeSelected;
  final List<VideoQuality>? qualities;
  final VideoQuality? currentQuality;
  final ValueChanged<VideoQuality>? onQualitySelected;
  final PlayerStyleConfig? styling;
  final PlayerTextConfig? messages;
  final PlayerVisibilityConfig? visibility;
  final void Function(String event, Map<String, dynamic> data)?
  onAnalyticsEvent;
  final VoidCallback? onCloseAudioSubtitles;
  final VoidCallback? onCloseEpisodes;
  final VoidCallback? onCloseSpeed;
  final VoidCallback? onCloseSettings;

  /// The list the settings menu opens on.
  final SettingsPage settingsPage;
  final bool isLive;

  /// A phone has no room on the bar, so your buttons sit in the settings menu.
  final bool showCustomButtons;

  const ResponsiveFilledPanels({
    super.key,
    this.showCustomButtons = false,
    this.settingsPage = SettingsPage.main,
    this.isLive = false,
    this.showAudioSubtitles = false,
    this.showEpisodes = false,
    this.showSpeed = false,
    this.showSettings = false,
    this.controller,
    this.audioTracks,
    this.currentAudioTrack,
    this.onAudioTrackSelected,
    this.subtitles,
    this.currentSubtitleTrack,
    this.onSubtitleSelected,
    this.episodes,
    this.currentEpisode,
    this.onEpisodeSelected,
    this.qualities,
    this.currentQuality,
    this.onQualitySelected,
    this.styling,
    this.messages,
    this.visibility,
    this.onAnalyticsEvent,
    this.onCloseAudioSubtitles,
    this.onCloseEpisodes,
    this.onCloseSpeed,
    this.onCloseSettings,
  });

  bool get isOpen =>
      showAudioSubtitles ||
      (showEpisodes && episodes != null) ||
      showSpeed ||
      showSettings;

  @override
  Widget build(BuildContext context) {
    if (showEpisodes && episodes != null) {
      return ResponsiveEpisodesPanel(
        horizontal: true,
        episodes: episodes!,
        currentEpisode: currentEpisode,
        onEpisodeSelected: onEpisodeSelected,
        styling: styling,
        messages: messages,
        onClose: onCloseEpisodes,
      );
    }

    if (showAudioSubtitles) {
      return _BottomSheetHost(
        onClose: onCloseAudioSubtitles,
        child: ResponsiveAudioSubtitlesPanel(
          immersive: true,
          audioTracks:
              (visibility?.showSettingsButton ?? true) &&
                  (subtitles?.isNotEmpty ?? false)
              ? null
              : audioTracks,
          currentAudioTrack: currentAudioTrack,
          onAudioTrackSelected: (track) {
            onAudioTrackSelected?.call(track);
            onCloseAudioSubtitles?.call();
          },
          subtitles: subtitles,
          currentSubtitleTrack: currentSubtitleTrack,
          onSubtitleSelected: (track) {
            onSubtitleSelected?.call(track);
            onCloseAudioSubtitles?.call();
          },
          styling: styling,
          messages: messages,
        ),
      );
    }

    if (showSpeed && controller != null) {
      return _BottomSheetHost(
        onClose: onCloseSpeed,
        child: ResponsiveSpeedPanel(
          asSheet: true,
          controller: controller!,
          styling: styling,
          messages: messages,
          onClose: onCloseSpeed,
        ),
      );
    }

    if (showSettings) {
      return _BottomSheetHost(
        onClose: onCloseSettings,
        child: PlayerMenuSheet(
          styling: styling,
          child: AdaptivePlayerSettingsSheet(
            key: ValueKey(settingsPage),
            initialPage: settingsPage,
            showCustomButtons: showCustomButtons,
            controller: controller,
            isLive: isLive,
            styling: styling,
            messages: messages,
            visibility: visibility,
            qualities: qualities,
            currentQuality: currentQuality,
            onQualitySelected: onQualitySelected,
            subtitles: subtitles,
            currentSubtitleTrack: currentSubtitleTrack,
            onSubtitleSelected: onSubtitleSelected,
            audioTracks: audioTracks,
            currentAudioTrack: currentAudioTrack,
            onAudioTrackSelected: onAudioTrackSelected,
            onDismiss: onCloseSettings,
            onAnalyticsEvent: onAnalyticsEvent,
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}

/// Holds a menu at the bottom. Tapping around it closes it.
class _BottomSheetHost extends StatelessWidget {
  final VoidCallback? onClose;
  final Widget child;

  const _BottomSheetHost({required this.onClose, required this.child});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onClose,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: GestureDetector(onTap: () {}, child: child),
      ),
    );
  }
}
