import 'package:material_ui/material_ui.dart';

import '../../core/constants/player_events.dart';
import '../watch/player_custom_buttons.dart';
import '../../core/constants/player_strings.dart';
import '../../youtube_player/models/youtube_player_config.dart';
import '../models/video_config.dart';
import '../../core/widgets/player_glyphs.dart';
import '../../core/widgets/player_tokens.dart';
import '../utils/video_player_web_safe.dart';
import 'adaptive_loop_toggle.dart';

enum SettingsPage { main, qualities, subtitles }

/// Player settings bottom sheet for video resolutions and subtitle selections (SRP).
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
  final void Function(String event, Map<String, dynamic> data)?
  onAnalyticsEvent;
  final VoidCallback? onDismiss;

  /// Lists the developer's own buttons too, for a phone.
  final bool showCustomButtons;

  /// Offers a loop switch for this video, for a phone, whose bar has none.
  final VideoPlayerController? loopController;

  const AdaptivePlayerSettingsSheet({
    super.key,
    this.showCustomButtons = false,
    this.loopController,
    this.styling,
    this.messages,
    this.visibility,
    this.qualities,
    this.currentQuality,
    this.onQualitySelected,
    this.subtitles,
    this.currentSubtitleTrack,
    this.onSubtitleSelected,
    this.onAnalyticsEvent,
    this.onDismiss,
  });

  @override
  State<AdaptivePlayerSettingsSheet> createState() =>
      AdaptivePlayerSettingsSheetState();
}

class AdaptivePlayerSettingsSheetState
    extends State<AdaptivePlayerSettingsSheet> {
  SettingsPage _currentPage = SettingsPage.main;

  bool _isArabicOrRtl(BuildContext context) {
    final msg = widget.messages ?? const PlayerTextConfig();
    return msg.resolveTextDirection(context) == TextDirection.rtl;
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = _isArabicOrRtl(context);
    final effectiveMessages = widget.messages ?? const PlayerTextConfig();

    Widget page;
    switch (_currentPage) {
      case SettingsPage.main:
        page = AdaptiveSettingsMainMenu(
          buttons: widget.showCustomButtons
              ? PlayerCustomButtons.of(context)
              : const [],
          onDismiss: widget.onDismiss,
          styling: widget.styling,
          messages: effectiveMessages,
          visibility: widget.visibility,
          currentQuality: widget.currentQuality,
          currentSubtitleTrack: widget.currentSubtitleTrack,
          qualities: widget.qualities,
          subtitles: widget.subtitles,
          onOpenQualities: () =>
              setState(() => _currentPage = SettingsPage.qualities),
          onOpenSubtitles: () =>
              setState(() => _currentPage = SettingsPage.subtitles),
          onAnalyticsEvent: widget.onAnalyticsEvent,
          loopController: widget.loopController,
        );
        break;
      case SettingsPage.qualities:
        page = AdaptiveSettingsQualitiesMenu(
          styling: widget.styling,
          messages: effectiveMessages,
          qualities: widget.qualities,
          currentQuality: widget.currentQuality,
          onBack: () => setState(() => _currentPage = SettingsPage.main),
          onQualitySelected: widget.onQualitySelected,
          onDismiss: widget.onDismiss,
        );
        break;
      case SettingsPage.subtitles:
        page = AdaptiveSettingsSubtitlesMenu(
          styling: widget.styling,
          messages: effectiveMessages,
          subtitles: widget.subtitles,
          currentSubtitleTrack: widget.currentSubtitleTrack,
          onBack: () => setState(() => _currentPage = SettingsPage.main),
          onSubtitleSelected: widget.onSubtitleSelected,
          onDismiss: widget.onDismiss,
        );
        break;
    }

    return Directionality(
      textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: Material(
        color: Colors.transparent,
        child: SafeArea(
          top: false,
          bottom: false,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: page,
          ),
        ),
      ),
    );
  }
}

/// Main settings menu displaying resolution and subtitles rows.
class AdaptiveSettingsMainMenu extends StatelessWidget {
  final PlayerStyleConfig? styling;
  final PlayerTextConfig? messages;
  final PlayerVisibilityConfig? visibility;
  final VideoQuality? currentQuality;
  final SubtitleTrack? currentSubtitleTrack;
  final List<VideoQuality>? qualities;
  final List<SubtitleTrack>? subtitles;
  final VoidCallback onOpenQualities;
  final VoidCallback onOpenSubtitles;
  final void Function(String event, Map<String, dynamic> data)?
  onAnalyticsEvent;

  final List<PlayerButton> buttons;
  final VoidCallback? onDismiss;
  final VideoPlayerController? loopController;

  const AdaptiveSettingsMainMenu({
    super.key,
    this.buttons = const [],
    this.loopController,
    this.onDismiss,
    this.styling,
    this.messages,
    this.visibility,
    this.currentQuality,
    this.currentSubtitleTrack,
    this.qualities,
    this.subtitles,
    required this.onOpenQualities,
    required this.onOpenSubtitles,
    this.onAnalyticsEvent,
  });

  @override
  Widget build(BuildContext context) {
    // A row appears only when there is something to choose.
    final showQuality =
        (visibility?.showQualitySetting ?? true) &&
        (qualities?.isNotEmpty ?? false);
    final showSubtitles =
        (visibility?.showSubtitlesSetting ?? true) &&
        (subtitles?.isNotEmpty ?? false);

    return ListView(
      key: const ValueKey('main_menu'),
      shrinkWrap: true,
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        if (showQuality)
          _SettingsRow(
            styling: styling,
            icon: styling?.icons.qualityIcon,
            fallbackIcon: Icons.hd,
            title: messages?.qualityText ?? 'Quality (Resolution)',
            value: currentQuality?.title ?? (messages?.autoText ?? 'Auto'),
            onTap: () {
              onAnalyticsEvent?.call(
                PlayerEvents.resolutionSettingsClicked,
                {},
              );
              onOpenQualities();
            },
          ),
        if (showSubtitles)
          _SettingsRow(
            styling: styling,
            icon: styling?.icons.subtitlesIcon,
            fallbackIcon: Icons.closed_caption,
            title: messages?.subtitlesText ?? PlayerStrings.subtitles,
            value:
                currentSubtitleTrack?.title ??
                (messages?.offText ?? PlayerStrings.off),
            onTap: () {
              onAnalyticsEvent?.call(PlayerEvents.subtitleSettingsClicked, {});
              onOpenSubtitles();
            },
          ),
        if (loopController != null && (visibility?.showLoopSetting ?? true))
          ValueListenableBuilder<VideoPlayerValue>(
            valueListenable: loopController!,
            builder: (context, value, _) => _SettingsRow(
              styling: styling,
              icon: styling?.icons.loopIcon,
              fallbackIcon: Icons.repeat_rounded,
              title: messages?.loopVideoText ?? PlayerStrings.loopVideo,
              toggle: IgnorePointer(
                child: AdaptiveLoopToggle(
                  controller: loopController!,
                  isLooping: value.isLooping,
                  styling: styling,
                  messages: messages,
                ),
              ),
              onTap: () => loopController!.setLooping(!value.isLooping),
            ),
          ),
        for (final button in buttons)
          _SettingsRow(
            styling: styling,
            icon: null,
            fallbackIcon: button.icon,
            title: button.label,
            onTap: () {
              onDismiss?.call();
              button.onTap();
            },
          ),
      ],
    );
  }
}

/// Qualities selection menu for picking video resolution.
class AdaptiveSettingsQualitiesMenu extends StatelessWidget {
  final PlayerStyleConfig? styling;
  final PlayerTextConfig? messages;
  final List<VideoQuality>? qualities;
  final VideoQuality? currentQuality;
  final VoidCallback onBack;
  final void Function(VideoQuality)? onQualitySelected;
  final VoidCallback? onDismiss;

  const AdaptiveSettingsQualitiesMenu({
    super.key,
    this.styling,
    this.messages,
    this.qualities,
    this.currentQuality,
    required this.onBack,
    this.onQualitySelected,
    this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final color = styling?.iconColor ?? Colors.white;
    return ListView(
      key: const ValueKey('qualities_menu'),
      shrinkWrap: true,
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      children: [
        ResponsiveSettingsBackHeader(
          title: messages?.qualityText ?? 'Quality (Resolution)',
          color: color,
          onBack: onBack,
        ),
        const SizedBox(height: 12),
        ...(qualities ?? const <VideoQuality>[]).map((quality) {
          return ResponsiveSettingsChoice(
            label: quality.title,
            note: quality.note,
            selected: currentQuality == quality,
            color: color,
            onTap: () {
              if (onDismiss != null) {
                onDismiss!();
              } else if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              }
              onQualitySelected?.call(quality);
            },
          );
        }),
      ],
    );
  }
}

/// Subtitles selection menu for picking active subtitle track.
class AdaptiveSettingsSubtitlesMenu extends StatelessWidget {
  final PlayerStyleConfig? styling;
  final PlayerTextConfig? messages;
  final List<SubtitleTrack>? subtitles;
  final SubtitleTrack? currentSubtitleTrack;
  final VoidCallback onBack;
  final void Function(SubtitleTrack?)? onSubtitleSelected;
  final VoidCallback? onDismiss;

  const AdaptiveSettingsSubtitlesMenu({
    super.key,
    this.styling,
    this.messages,
    this.subtitles,
    this.currentSubtitleTrack,
    required this.onBack,
    this.onSubtitleSelected,
    this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final color = styling?.iconColor ?? Colors.white;
    return ListView(
      key: const ValueKey('subtitles_menu'),
      shrinkWrap: true,
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      children: [
        ResponsiveSettingsBackHeader(
          title: messages?.subtitlesText ?? 'Subtitles',
          color: color,
          onBack: onBack,
        ),
        ResponsiveSettingsChoice(
          label: messages?.offText ?? 'Off',
          selected: currentSubtitleTrack == null,
          color: color,
          onTap: () {
            if (onDismiss != null) {
              onDismiss!();
            } else if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            }
            onSubtitleSelected?.call(null);
          },
        ),
        ...(subtitles ?? const <SubtitleTrack>[]).map((track) {
          return ResponsiveSettingsChoice(
            label: track.title,
            selected: currentSubtitleTrack?.id == track.id,
            color: color,
            onTap: () {
              if (onDismiss != null) {
                onDismiss!();
              } else if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              }
              onSubtitleSelected?.call(track);
            },
          );
        }),
      ],
    );
  }
}

/// Back control and title for a settings page.
class ResponsiveSettingsBackHeader extends StatelessWidget {
  final String title;
  final Color color;
  final VoidCallback onBack;

  const ResponsiveSettingsBackHeader({
    super.key,
    required this.title,
    required this.color,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 12),
        Row(
          children: [
            IconButton(
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
              onPressed: onBack,
              icon: PlayerGlyphIcon(
                Icons.arrow_back,
                color: color,
                size: 20,
                textDirection: Directionality.of(context),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: PlayerTokens.menuHeader,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const Divider(color: PlayerTokens.menuBorder, height: 1),
        const SizedBox(height: 4),
      ],
    );
  }
}

/// One centered choice in the quality or subtitle list.
class ResponsiveSettingsChoice extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;
  final String? note;

  const ResponsiveSettingsChoice({
    super.key,
    required this.label,
    this.note,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? Colors.white.withValues(alpha: 0.07)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: SizedBox(
          height: 40,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: color,
                      fontSize: 13,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
                if (note != null)
                  Text(
                    note!,
                    style: TextStyle(
                      color: color.withValues(alpha: 0.55),
                      fontSize: 11,
                    ),
                  ),
                if (selected) ...[
                  const SizedBox(width: 8),
                  const PlayerGlyphIcon(
                    Icons.check_rounded,
                    color: PlayerTokens.accent,
                    size: 18,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One line of the settings menu: what it is and what is chosen.
class _SettingsRow extends StatelessWidget {
  final PlayerStyleConfig? styling;
  final PlayerIcon? icon;
  final IconData fallbackIcon;
  final String title;

  /// What is chosen now. A row with none is a plain button.
  final String? value;
  final VoidCallback onTap;

  /// A switch in place of a chosen value.
  final Widget? toggle;

  const _SettingsRow({
    this.toggle,
    required this.styling,
    required this.icon,
    required this.fallbackIcon,
    required this.title,
    this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final muted = styling?.iconColor.withValues(alpha: 0.7) ?? Colors.white70;
    final value = this.value;
    return ListTile(
      dense: true,
      visualDensity: VisualDensity.compact,
      leading: PlayerIcon.resolve(
        context,
        icon: icon,
        fallbackIcon: fallbackIcon,
        defaultColor: styling?.iconColor ?? Colors.white,
        defaultSize: 20,
      ),
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style:
            styling?.settingItemTextStyle ??
            const TextStyle(color: Colors.white, fontSize: 13),
      ),
      trailing: value == null
          ? toggle
          : ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 130),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Flexible(
                    child: Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: muted),
                    ),
                  ),
                  const SizedBox(width: 4),
                  PlayerGlyphIcon(Icons.chevron_right, color: muted, size: 20),
                ],
              ),
            ),
      onTap: onTap,
    );
  }
}
