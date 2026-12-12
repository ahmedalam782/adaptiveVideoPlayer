import 'package:material_ui/material_ui.dart';

import '../../core/constants/player_events.dart';
import '../watch/player_custom_buttons.dart';
import '../../core/constants/player_strings.dart';
import '../../core/widgets/player_glyphs.dart';
import '../../core/widgets/player_tokens.dart';
import '../../youtube_player/models/youtube_player_config.dart';
import '../models/video_config.dart';
import '../utils/live_playback.dart';
import '../utils/video_player_web_safe.dart';
import 'adaptive_fullscreen_button.dart';
import 'adaptive_live_dvr_bar.dart';
import 'adaptive_loop_toggle.dart';
import 'adaptive_progress_bar.dart';
import 'adaptive_settings_button.dart';
import 'adaptive_subtitles_button.dart';
import 'adaptive_volume_control.dart';
import '../../core/extensions/player_duration_extensions.dart';

/// The single-row glass control bar.
///
/// Play/pause, skip, time, progress, volume, speed and quality chips and the
/// remaining actions. A button shows only when its data or callback is given.
class AdaptiveInlineBottomBar extends StatelessWidget {
  final VideoPlayerController controller;
  final bool isFullScreen;
  final bool isLive;
  final PlayerStyleConfig? styling;
  final PlayerTextConfig? messages;
  final PlayerVisibilityConfig? visibility;
  final List<VideoQuality>? qualities;
  final VideoQuality? currentQuality;
  final void Function(VideoQuality)? onQualitySelected;
  final List<SubtitleTrack>? subtitles;
  final SubtitleTrack? currentSubtitleTrack;
  final void Function(SubtitleTrack?)? onSubtitleSelected;
  final List<VideoChapter>? chapters;
  final void Function(String event, Map<String, dynamic> data)?
  onAnalyticsEvent;
  final VoidCallback? onEnterFullscreen;
  final VoidCallback? onExitFullscreen;
  final VoidCallback? onSettingsPressed;

  /// Opens the quality list. Without it the settings open instead.
  final VoidCallback? onQualityPressed;
  final VoidCallback? onMiniPlayerPressed;
  final bool showSkipButtons;
  final Duration skipDuration;
  final double? dragPosition;
  final ValueChanged<double>? onDragChanged;
  final ValueChanged<double>? onDragEnd;
  final PlayerPlaybackConfig? playback;

  /// Optional video/episode title
  final String? title;

  /// Optional episodes list
  final List<VideoEpisode>? episodes;

  /// Callback when Next Episode button is pressed
  final VoidCallback? onNextEpisode;

  /// Callback when Episodes button is pressed
  final VoidCallback? onEpisodesPressed;

  /// Optional audio tracks
  final List<AudioTrack>? audioTracks;

  /// Callback when Audio & Subtitles button is pressed
  final VoidCallback? onAudioSubtitlesPressed;

  /// Callback when Speed button is pressed
  final VoidCallback? onSpeedPressed;

  const AdaptiveInlineBottomBar({
    super.key,
    required this.controller,
    required this.isFullScreen,
    required this.isLive,
    this.styling,
    this.messages,
    this.visibility,
    this.qualities,
    this.currentQuality,
    this.onQualitySelected,
    this.subtitles,
    this.currentSubtitleTrack,
    this.onSubtitleSelected,
    this.chapters,
    this.onAnalyticsEvent,
    this.onEnterFullscreen,
    this.onExitFullscreen,
    this.onSettingsPressed,
    this.onQualityPressed,
    this.onMiniPlayerPressed,
    this.showSkipButtons = true,
    this.skipDuration = const Duration(seconds: 10),
    this.dragPosition,
    this.onDragChanged,
    this.onDragEnd,
    this.playback,
    this.title,
    this.episodes,
    this.onNextEpisode,
    this.onEpisodesPressed,
    this.audioTracks,
    this.onAudioSubtitlesPressed,
    this.onSpeedPressed,
  });

  void _seekRelative(Duration offset) {
    final current = controller.value.position;
    final total = controller.value.duration;
    final target = (current + offset);
    final clamped = target < Duration.zero
        ? Duration.zero
        : (target > total ? total : target);
    controller.seekTo(clamped);
    onAnalyticsEvent?.call(PlayerEvents.videoSeek, {
      PlayerEvents.paramToPosition: clamped.inSeconds,
    });
  }

  void _togglePlayback(VideoPlayerValue value) {
    if (value.isPlaying) {
      pausePlayback(controller);
      onAnalyticsEvent?.call(PlayerEvents.videoPaused, {
        PlayerEvents.paramPosition: controller.value.position.inSeconds,
      });
    } else {
      if (value.position >= value.duration && value.duration > Duration.zero) {
        controller.seekTo(Duration.zero);
      }
      resumePlayback(controller);
      onAnalyticsEvent?.call(PlayerEvents.videoPlayed, {
        PlayerEvents.paramPosition: controller.value.position.inSeconds,
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final effectiveVisibility = visibility ?? const PlayerVisibilityConfig();
    final iconColor = styling?.iconColor ?? Colors.white;
    final textColor = styling?.textColor ?? Colors.white;

    // Media controls keep left-to-right order in every language unless the
    // developer asks for a mirrored bar.
    final isRtl =
        (playback?.mirrorProgressBarInRtl ?? false) &&
        (messages?.resolveTextDirection(context) ??
                Directionality.maybeOf(context)) ==
            TextDirection.rtl;
    final textDirection = isRtl ? TextDirection.rtl : TextDirection.ltr;

    return Directionality(
      textDirection: textDirection,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final isCompact = width < 500;
          final isUltraCompact = width < 380;
          final canShowSkip =
              showSkipButtons &&
              effectiveVisibility.showSkipButtons &&
              !isLive &&
              width > 720;

          final inTopBar = effectiveVisibility.showActionsInTopBar;
          final showVolume = effectiveVisibility.showVolumeButton;
          final showVolumeSlider = showVolume && width >= 900;
          final showTime = effectiveVisibility.showTimeDisplay && !isLive;
          final showFullscreen = effectiveVisibility.showFullscreenButton;
          final showMiniPlayer =
              !inTopBar &&
              effectiveVisibility.showMiniPlayerButton &&
              onMiniPlayerPressed != null &&
              !isFullScreen &&
              width > 460;
          final showSettings =
              !inTopBar &&
              effectiveVisibility.showSettingsButton &&
              width > 280;
          final showProgressBar =
              effectiveVisibility.showProgressBar && !isLive;

          final hasSubtitles = subtitles != null && subtitles!.isNotEmpty;
          final showAudioSubtitles =
              !inTopBar &&
              effectiveVisibility.showAudioSubtitlesButton &&
              onAudioSubtitlesPressed != null &&
              ((audioTracks != null && audioTracks!.isNotEmpty) ||
                  hasSubtitles);
          // The audio and subtitles button uses the same glyph, so only one of
          // the two shows.
          final showQuickSubtitles =
              !inTopBar &&
              !showAudioSubtitles &&
              effectiveVisibility.showCaptionsSetting &&
              hasSubtitles &&
              width > 640;
          final showSpeed =
              !isLive &&
              !inTopBar &&
              effectiveVisibility.showSpeedButton &&
              onSpeedPressed != null;
          final quality =
              currentQuality ??
              ((qualities?.isNotEmpty ?? false) ? qualities!.first : null);
          final showQuality = showSettings && quality != null && width > 640;

          final height = styling?.bottomBarHeight ?? (isCompact ? 48.0 : 60.0);
          final margin =
              styling?.bottomBarMargin ??
              (isCompact
                  ? const EdgeInsets.fromLTRB(8, 0, 8, 8)
                  : const EdgeInsets.fromLTRB(20, 0, 20, 20));
          final padding =
              styling?.bottomBarPadding ??
              EdgeInsets.symmetric(horizontal: isCompact ? 4.0 : 11.0);
          final radius =
              styling?.bottomBarBorderRadius?.resolve(textDirection) ??
              BorderRadius.circular(isCompact ? 14 : 18);
          final timeStyle =
              styling?.timeTextStyle ??
              TextStyle(
                fontSize: isCompact ? 11 : 13,
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
              );

          return Padding(
            padding: margin,
            child: ValueListenableBuilder(
              valueListenable: controller,
              builder: (context, VideoPlayerValue value, child) {
                final chapter = width > 640 && showProgressBar
                    ? VideoChapter.findChapterAt(chapters, value.position)
                    : null;

                final bar = SizedBox(
                  height: height,
                  child: Stack(
                    // The seek preview rises above the bar.
                    clipBehavior: Clip.none,
                    children: [
                      // The glass sits behind the row, not around it, so the
                      // seek preview can rise above the bar without clipping.
                      Positioned.fill(
                        child: PlayerGlass(
                          blurred: styling?.useGlassmorphicControls ?? true,
                          color: styling?.controlsBackgroundColor,
                          borderRadius: radius,
                        ),
                      ),
                      Positioned.fill(
                        child: Padding(
                          padding: padding,
                          child: Row(
                            children: [
                              _BarPlayButton(
                                styling: styling,
                                messages: messages,
                                isPlaying: value.isPlaying,
                                onTap: () => _togglePlayback(value),
                                diameter: isCompact ? 32 : 38,
                              ),
                              if (effectiveVisibility.showStopButton)
                                _BarIconButton(
                                  color: iconColor,
                                  tooltip:
                                      messages?.stopVideoText ??
                                      PlayerStrings.stop,
                                  icon: styling?.icons.stopIcon,
                                  fallbackIcon: Icons.stop_rounded,
                                  boxSize: isCompact ? 32 : 40,
                                  onTap: () {
                                    pausePlayback(controller);
                                    controller.seekTo(Duration.zero);
                                    onAnalyticsEvent?.call(
                                      PlayerEvents.videoStopped,
                                      {PlayerEvents.paramPosition: 0},
                                    );
                                  },
                                ),
                              if (effectiveVisibility.showNextEpisodeButton &&
                                  onNextEpisode != null &&
                                  width > 480)
                                _BarIconButton(
                                  color: iconColor,
                                  tooltip:
                                      messages?.nextEpisodeText ??
                                      'Next Episode',
                                  icon: styling?.icons.nextEpisodeIcon,
                                  fallbackIcon: Icons.skip_next_rounded,
                                  onTap: onNextEpisode,
                                ),
                              if (canShowSkip) ...[
                                _BarIconButton(
                                  color: iconColor,
                                  tooltip:
                                      messages?.skipBackwardText ??
                                      PlayerStrings.seekBackward,
                                  icon: styling?.icons.skipBackwardIcon,
                                  fallbackIcon: PlayerGlyphIcon.skipIcon(
                                    skipDuration,
                                    forward: false,
                                  ),
                                  iconSize: 23,
                                  onTap: () => _seekRelative(-skipDuration),
                                ),
                                _BarIconButton(
                                  color: iconColor,
                                  tooltip:
                                      messages?.skipForwardText ??
                                      PlayerStrings.seekForward,
                                  icon: styling?.icons.skipForwardIcon,
                                  fallbackIcon: PlayerGlyphIcon.skipIcon(
                                    skipDuration,
                                    forward: true,
                                  ),
                                  iconSize: 23,
                                  onTap: () => _seekRelative(skipDuration),
                                ),
                              ],
                              if (showTime) ...[
                                SizedBox(width: isCompact ? 4 : 8),
                                // Time reads left to right in every language.
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  textDirection: TextDirection.ltr,
                                  children: [
                                    Text(
                                      value.position.formatTime(),
                                      style: timeStyle.copyWith(
                                        color: textColor,
                                      ),
                                    ),
                                    if (!isUltraCompact) ...[
                                      Text(
                                        ' / ',
                                        style: timeStyle.copyWith(
                                          color: textColor.withValues(
                                            alpha: 0.55,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        value.duration.formatTime(),
                                        style: timeStyle.copyWith(
                                          color: textColor.withValues(
                                            alpha: 0.55,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                              if (showProgressBar)
                                Expanded(
                                  child: AdaptiveProgressBar(
                                    controller: controller,
                                    dragPosition: dragPosition,
                                    onDragChanged: (val) {
                                      onDragChanged?.call(val);
                                      controller.seekTo(
                                        Duration(milliseconds: val.round()),
                                      );
                                    },
                                    onDragEnd: (val) => onDragEnd?.call(val),
                                    styling: styling,
                                    chapters: chapters,
                                    playback: playback,
                                    messages: messages,
                                    onAnalyticsEvent: onAnalyticsEvent,
                                    padding: EdgeInsets.zero,
                                  ),
                                )
                              else if (isLive)
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    child: AdaptiveLiveDvrBar(
                                      controller: controller,
                                      styling: styling,
                                      messages: messages,
                                      inline: true,
                                    ),
                                  ),
                                )
                              else
                                const Spacer(),
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  // Narrow bars give less to the actions so the row fits.
                                  maxWidth: (width * (width < 900 ? 0.42 : 0.5))
                                      .clamp(88.0, 560.0),
                                ),
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  reverse: true,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (showVolume)
                                        AdaptiveVolumeControl(
                                          controller: controller,
                                          styling: styling,
                                          messages: messages,
                                          allowExpand:
                                              !showVolumeSlider && width > 420,
                                        ),
                                      if (showVolumeSlider) ...[
                                        _VolumeSlider(
                                          controller: controller,
                                          volume: value.volume,
                                          styling: styling,
                                        ),
                                        const SizedBox(width: 8),
                                      ],
                                      if (effectiveVisibility
                                              .showCenteredTitle &&
                                          title != null &&
                                          title!.isNotEmpty &&
                                          width > 700)
                                        ConstrainedBox(
                                          constraints: BoxConstraints(
                                            maxWidth: width > 950 ? 150 : 80,
                                          ),
                                          child: Tooltip(
                                            message: title!,
                                            child: Text(
                                              title!,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                color: textColor.withValues(
                                                  alpha: 0.85,
                                                ),
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ),
                                      if (showSpeed)
                                        styling?.icons.speedIcon != null
                                            ? _BarIconButton(
                                                color: iconColor,
                                                tooltip:
                                                    messages
                                                        ?.playbackSpeedText ??
                                                    'Speed',
                                                icon: styling?.icons.speedIcon,
                                                fallbackIcon:
                                                    Icons.speed_rounded,
                                                onTap: onSpeedPressed,
                                              )
                                            : PlayerBarChip(
                                                label:
                                                    '${_formatSpeed(value.playbackSpeed)}x',
                                                tooltip:
                                                    messages
                                                        ?.playbackSpeedText ??
                                                    'Speed',
                                                color: iconColor,
                                                onTap: onSpeedPressed,
                                              ),
                                      if (showQuality)
                                        PlayerBarChip(
                                          label: quality.title,
                                          tooltip:
                                              messages?.qualityText ??
                                              PlayerStrings.quality,
                                          color: iconColor,
                                          onTap:
                                              onQualityPressed ??
                                              onSettingsPressed,
                                        ),
                                      if (!inTopBar &&
                                          effectiveVisibility.showLoopSetting &&
                                          !isLive &&
                                          width > 760)
                                        AdaptiveLoopToggle(
                                          controller: controller,
                                          isLooping: value.isLooping,
                                          styling: styling,
                                          messages: messages,
                                        ),
                                      if (showQuickSubtitles)
                                        AdaptiveSubtitlesButton(
                                          subtitles: subtitles,
                                          currentSubtitleTrack:
                                              currentSubtitleTrack,
                                          onSubtitleSelected:
                                              onSubtitleSelected,
                                          onSettingsPressed: onSettingsPressed,
                                          styling: styling,
                                          messages: messages,
                                        ),
                                      if (showAudioSubtitles)
                                        _BarIconButton(
                                          color: iconColor,
                                          tooltip:
                                              messages?.audioAndSubtitlesText ??
                                              'Audio & Subtitles',
                                          icon:
                                              styling?.icons.audioSubtitlesIcon,
                                          fallbackIcon:
                                              Icons.subtitles_outlined,
                                          onTap: onAudioSubtitlesPressed,
                                        ),
                                      if (!inTopBar &&
                                          effectiveVisibility
                                              .showEpisodesButton &&
                                          episodes != null &&
                                          episodes!.isNotEmpty &&
                                          onEpisodesPressed != null)
                                        _BarIconButton(
                                          color: iconColor,
                                          tooltip:
                                              messages?.episodesText ??
                                              'Episodes',
                                          icon: styling?.icons.episodesIcon,
                                          fallbackIcon:
                                              Icons.video_library_outlined,
                                          onTap: onEpisodesPressed,
                                        ),
                                      if (!inTopBar)
                                        PlayerCustomButtons(color: iconColor),
                                      if (showSettings)
                                        AdaptiveSettingsButton(
                                          isFullScreen: isFullScreen,
                                          styling: styling,
                                          messages: messages,
                                          qualities: qualities,
                                          currentQuality: currentQuality,
                                          onQualitySelected: onQualitySelected,
                                          subtitles: subtitles,
                                          currentSubtitleTrack:
                                              currentSubtitleTrack,
                                          onSubtitleSelected:
                                              onSubtitleSelected,
                                          onAnalyticsEvent: onAnalyticsEvent,
                                          onPressed: onSettingsPressed,
                                        ),
                                      if (showMiniPlayer)
                                        _BarIconButton(
                                          color: iconColor,
                                          tooltip:
                                              messages?.miniPlayerText ??
                                              PlayerStrings.miniPlayer,
                                          icon: styling?.icons.miniPlayerIcon,
                                          fallbackIcon: Icons
                                              .picture_in_picture_alt_rounded,
                                          onTap: onMiniPlayerPressed,
                                        ),
                                      if (showFullscreen)
                                        AdaptiveFullscreenButton(
                                          isFullScreen: isFullScreen,
                                          styling: styling,
                                          messages: messages,
                                          onEnterFullscreen: onEnterFullscreen,
                                          onExitFullscreen: onExitFullscreen,
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );

                if (chapter == null) return bar;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PlayerGlass(
                      blurred: styling?.useGlassmorphicControls ?? true,
                      borderRadius: BorderRadius.circular(10),
                      height: 30,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Center(
                        widthFactor: 1,
                        child: Text(
                          chapter.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: textColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    bar,
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }

  static String _formatSpeed(double speed) => speed == speed.roundToDouble()
      ? speed.toStringAsFixed(0)
      : speed.toString();
}

/// The short volume slider shown beside the speaker on wide players.
class _VolumeSlider extends StatelessWidget {
  final VideoPlayerController controller;
  final double volume;
  final PlayerStyleConfig? styling;

  const _VolumeSlider({
    required this.controller,
    required this.volume,
    this.styling,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 64,
      height: 40,
      child: SliderTheme(
        data: SliderTheme.of(context).copyWith(
          trackHeight: 4,
          activeTrackColor: styling?.volumeSliderActiveColor ?? Colors.white,
          inactiveTrackColor:
              styling?.volumeSliderInactiveColor ??
              Colors.white.withValues(alpha: 0.22),
          thumbColor: styling?.volumeSliderThumbColor ?? Colors.white,
          thumbShape: RoundSliderThumbShape(
            enabledThumbRadius: styling?.volumeSliderThumbRadius ?? 5.5,
          ),
          overlayShape: SliderComponentShape.noOverlay,
        ),
        child: Slider(
          value: volume.clamp(0.0, 1.0),
          onChanged: controller.setVolume,
        ),
      ),
    );
  }
}

class _BarIconButton extends StatelessWidget {
  final String tooltip;
  final VoidCallback? onTap;
  final IconData fallbackIcon;
  final PlayerIcon? icon;
  final Color color;
  final double iconSize;
  final double boxSize;

  const _BarIconButton({
    required this.tooltip,
    required this.onTap,
    required this.fallbackIcon,
    required this.color,
    this.icon,
    this.iconSize = 20,
    this.boxSize = 40,
  });

  @override
  Widget build(BuildContext context) {
    return PlayerBarButton(
      tooltip: tooltip,
      onTap: onTap,
      size: boxSize,
      child: PlayerIcon.resolve(
        context,
        icon: icon,
        fallbackIcon: fallbackIcon,
        defaultColor: color,
        defaultSize: iconSize,
      ),
    );
  }
}

/// A white circle with a dark glyph. A developer's own play or pause icon is
/// shown as it is, without the circle.
class _BarPlayButton extends StatelessWidget {
  final PlayerStyleConfig? styling;
  final PlayerTextConfig? messages;
  final bool isPlaying;
  final VoidCallback onTap;
  final double diameter;

  const _BarPlayButton({
    required this.styling,
    required this.messages,
    required this.isPlaying,
    required this.onTap,
    required this.diameter,
  });

  @override
  Widget build(BuildContext context) {
    final custom = isPlaying
        ? styling?.icons.pauseIcon
        : styling?.icons.playIcon;
    final icon = PlayerIcon.resolve(
      context,
      icon: custom,
      fallbackIcon: isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
      defaultColor: custom == null
          ? PlayerTokens.ink
          : styling?.iconColor ?? Colors.white,
      defaultSize: custom == null ? diameter * 0.47 : 22,
    );
    return PlayerBarButton(
      tooltip: isPlaying
          ? (messages?.pauseText ?? PlayerStrings.pause)
          : (messages?.playText ?? PlayerStrings.play),
      onTap: onTap,
      child: custom != null
          ? icon
          : Container(
              width: diameter,
              height: diameter,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: icon,
            ),
    );
  }
}
