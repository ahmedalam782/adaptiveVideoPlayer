import 'package:material_ui/material_ui.dart';

import '../../core/constants/player_events.dart';
import '../../core/widgets/player_tokens.dart';
import '../../youtube_player/models/youtube_player_config.dart';
import '../models/video_config.dart';
import '../utils/player_chrome_utils.dart';
import '../utils/video_player_web_safe.dart';
import '../watch/player_custom_buttons.dart';
import 'adaptive_speed_stepper_popup.dart';
import 'player_menu.dart';

enum SettingsPage { main, qualities, subtitles, speed, audio, loop }

/// The contents of every player menu: the settings list and the lists of
/// qualities, speeds, subtitles and audio tracks it leads to.
class AdaptivePlayerSettingsSheet extends StatefulWidget {
  final PlayerStyleConfig? styling;
  final PlayerTextConfig? messages;
  final PlayerVisibilityConfig? visibility;
  final List<VideoQuality>? qualities;
  final VideoQuality? currentQuality;
  final void Function(VideoQuality)? onQualitySelected;
  final List<SubtitleTrack>? subtitles;
  final SubtitleTrack? currentSubtitleTrack;
  final void Function(SubtitleTrack?)? onSubtitleSelected;
  final List<AudioTrack>? audioTracks;
  final AudioTrack? currentAudioTrack;
  final void Function(AudioTrack)? onAudioTrackSelected;
  final void Function(String event, Map<String, dynamic> data)?
  onAnalyticsEvent;
  final VoidCallback? onDismiss;

  /// Lists the developer's own buttons too, for a phone.
  final bool showCustomButtons;

  /// Needed to offer speed and loop.
  final VideoPlayerController? controller;

  /// A live video has no speed or loop.
  final bool isLive;

  /// The list to open on. Any other than [SettingsPage.main] stands alone,
  /// without a way back.
  final SettingsPage initialPage;

  const AdaptivePlayerSettingsSheet({
    super.key,
    this.showCustomButtons = false,
    this.controller,
    this.isLive = false,
    this.initialPage = SettingsPage.main,
    this.styling,
    this.messages,
    this.visibility,
    this.qualities,
    this.currentQuality,
    this.onQualitySelected,
    this.subtitles,
    this.currentSubtitleTrack,
    this.onSubtitleSelected,
    this.audioTracks,
    this.currentAudioTrack,
    this.onAudioTrackSelected,
    this.onAnalyticsEvent,
    this.onDismiss,
  });

  @override
  State<AdaptivePlayerSettingsSheet> createState() =>
      AdaptivePlayerSettingsSheetState();
}

class AdaptivePlayerSettingsSheetState
    extends State<AdaptivePlayerSettingsSheet> {
  late SettingsPage _currentPage = widget.initialPage;

  void _open(SettingsPage page) => setState(() => _currentPage = page);

  /// Closes the menu, then applies the choice.
  void _choose(VoidCallback apply) {
    final dismiss = widget.onDismiss;
    if (dismiss != null) {
      dismiss();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
    apply();
  }

  @override
  Widget build(BuildContext context) {
    final direction = (widget.messages ?? const PlayerTextConfig())
        .resolveTextDirection(context);
    final text = PlayerTextConfig.orBuiltIn(
      widget.messages,
      rtl: direction == TextDirection.rtl,
    );
    final color = widget.styling?.iconColor ?? Colors.white;
    final accent =
        widget.styling?.progressBarPlayedColor ?? PlayerTokens.accent;
    final back = widget.initialPage == SettingsPage.main
        ? () => _open(SettingsPage.main)
        : null;

    PlayerMenuChoice choice(
      String label, {
      required bool selected,
      required VoidCallback onPick,
      String? note,
    }) => PlayerMenuChoice(
      label: label,
      note: note,
      selected: selected,
      color: color,
      accent: accent,
      onTap: () => _choose(onPick),
    );

    final List<Widget> children;
    switch (_currentPage) {
      case SettingsPage.main:
        children = [
          AdaptiveSettingsMainMenu(
            settings: widget,
            messages: text,
            onOpen: _open,
          ),
        ];
      case SettingsPage.qualities:
        children = [
          PlayerMenuHeader(title: text.qualityText, onBack: back),
          for (final quality in widget.qualities ?? const <VideoQuality>[])
            choice(
              quality.title,
              note: quality.note,
              selected:
                  (widget.currentQuality ?? widget.qualities!.first) == quality,
              onPick: () => widget.onQualitySelected?.call(quality),
            ),
        ];
      case SettingsPage.speed:
        final current = widget.controller?.value.playbackSpeed ?? 1.0;
        children = [
          PlayerMenuHeader(title: text.playbackSpeedText, onBack: back),
          for (final speed in ResponsiveSpeedPanel.defaultSpeeds)
            choice(
              PlayerChromeUtils.playbackRateLabel(speed),
              note: speed == 1.0 ? text.normalSpeedText : null,
              selected: (current - speed).abs() < 0.05,
              onPick: () => widget.controller?.setPlaybackSpeed(speed),
            ),
        ];
      case SettingsPage.subtitles:
        children = [
          PlayerMenuHeader(title: text.subtitlesText, onBack: back),
          choice(
            text.offText,
            selected: widget.currentSubtitleTrack == null,
            onPick: () => widget.onSubtitleSelected?.call(null),
          ),
          for (final track in widget.subtitles ?? const <SubtitleTrack>[])
            choice(
              track.title,
              selected: widget.currentSubtitleTrack?.id == track.id,
              onPick: () => widget.onSubtitleSelected?.call(track),
            ),
        ];
      case SettingsPage.audio:
        final tracks = widget.audioTracks ?? const <AudioTrack>[];
        final current = widget.currentAudioTrack ?? tracks.firstOrNull;
        children = [
          PlayerMenuHeader(title: text.audioText, onBack: back),
          for (final track in tracks)
            choice(
              track.label,
              selected: current?.id == track.id,
              onPick: () => widget.onAudioTrackSelected?.call(track),
            ),
        ];
      case SettingsPage.loop:
        final looping = widget.controller?.value.isLooping ?? false;
        children = [
          PlayerMenuHeader(title: text.loopVideoText, onBack: back),
          for (final on in const [false, true])
            choice(
              on ? text.loopOnText : text.loopOffText,
              selected: looping == on,
              onPick: () => widget.controller?.setLooping(on),
            ),
        ];
    }

    return Directionality(
      textDirection: direction,
      child: Material(
        color: Colors.transparent,
        child: SafeArea(
          top: false,
          bottom: false,
          child: ListView(
            key: ValueKey(_currentPage),
            shrinkWrap: true,
            padding: const EdgeInsets.all(6),
            children: children,
          ),
        ),
      ),
    );
  }
}

/// The settings list: each row shows what is chosen and opens its choices.
class AdaptiveSettingsMainMenu extends StatelessWidget {
  final AdaptivePlayerSettingsSheet settings;
  final PlayerTextConfig messages;
  final ValueChanged<SettingsPage> onOpen;

  const AdaptiveSettingsMainMenu({
    super.key,
    required this.settings,
    required this.messages,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final visibility = settings.visibility;
    final styling = settings.styling;
    final controller = settings.isLive ? null : settings.controller;
    final audio = settings.audioTracks ?? const <AudioTrack>[];

    // A row appears only when there is something to choose.
    final showQuality =
        (visibility?.showQualitySetting ?? true) &&
        (settings.qualities?.isNotEmpty ?? false);
    final showSubtitles =
        (visibility?.showSubtitlesSetting ?? true) &&
        (settings.subtitles?.isNotEmpty ?? false);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PlayerMenuHeader(title: messages.playerSettingsText),
        if (showQuality)
          PlayerMenuRow(
            styling: styling,
            icon: styling?.icons.qualityIcon,
            fallbackIcon: Icons.hd,
            title: messages.qualityText,
            value:
                settings.currentQuality?.title ??
                settings.qualities!.first.title,
            onTap: () {
              settings.onAnalyticsEvent?.call(
                PlayerEvents.resolutionSettingsClicked,
                {},
              );
              onOpen(SettingsPage.qualities);
            },
          ),
        if (controller != null &&
            (visibility?.showPlaybackSpeedSetting ?? true))
          PlayerMenuRow(
            styling: styling,
            icon: styling?.icons.speedIcon,
            fallbackIcon: Icons.speed_rounded,
            title: messages.playbackSpeedText,
            value: PlayerChromeUtils.playbackRateLabel(
              controller.value.playbackSpeed,
            ),
            onTap: () => onOpen(SettingsPage.speed),
          ),
        if (showSubtitles)
          PlayerMenuRow(
            styling: styling,
            icon: styling?.icons.subtitlesIcon,
            fallbackIcon: Icons.closed_caption,
            title: messages.subtitlesText,
            value: settings.currentSubtitleTrack?.title ?? messages.offText,
            onTap: () {
              settings.onAnalyticsEvent?.call(
                PlayerEvents.subtitleSettingsClicked,
                {},
              );
              onOpen(SettingsPage.subtitles);
            },
          ),
        if (audio.isNotEmpty)
          PlayerMenuRow(
            styling: styling,
            icon: styling?.icons.volumeHighIcon,
            fallbackIcon: Icons.volume_up_rounded,
            title: messages.audioText,
            value: (settings.currentAudioTrack ?? audio.first).label,
            onTap: () => onOpen(SettingsPage.audio),
          ),
        if (controller != null && (visibility?.showLoopSetting ?? true))
          PlayerMenuRow(
            styling: styling,
            icon: styling?.icons.loopIcon,
            fallbackIcon: Icons.repeat_rounded,
            title: messages.loopVideoText,
            value: controller.value.isLooping
                ? messages.loopOnText
                : messages.loopOffText,
            onTap: () => onOpen(SettingsPage.loop),
          ),
        if (settings.showCustomButtons)
          for (final button in PlayerCustomButtons.of(context))
            PlayerMenuRow(
              styling: styling,
              fallbackIcon: button.icon,
              title: button.label,
              onTap: () {
                settings.onDismiss?.call();
                button.onTap();
              },
            ),
      ],
    );
  }
}
