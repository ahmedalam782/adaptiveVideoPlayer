import 'package:material_ui/material_ui.dart';

import '../../utils/live_playback.dart';
import '../adaptive_live_dvr_bar.dart';
import '../../watch/watch_scope.dart';
import '../../../core/constants/player_events.dart';
import '../../../youtube_player/models/youtube_player_config.dart';
import '../../models/video_config.dart';
import '../../utils/player_chrome_utils.dart';
import '../../utils/video_player_web_safe.dart';
import '../adaptive_progress_bar.dart';
import '../../../core/widgets/player_tokens.dart';
import '../../../core/widgets/player_glyphs.dart';

/// Phone-only controls for normal video.
///
/// A top row, a centred transport and one glass bar. A button shows only when
/// its data or callback is given.
class MobilePlayerChrome extends StatelessWidget {
  final VideoPlayerController controller;
  final bool isFullScreen;
  final bool isLive;
  final String? viewerCount;
  final PlayerStyleConfig? styling;
  final PlayerTextConfig? messages;
  final PlayerVisibilityConfig? visibility;
  final PlayerPlaybackConfig? playback;
  final List<VideoChapter>? chapters;
  final void Function(String event, Map<String, dynamic> data)?
  onAnalyticsEvent;
  final String? title;
  final VideoEpisode? currentEpisode;
  final List<VideoEpisode>? episodes;
  final List<AudioTrack>? audioTracks;
  final List<SubtitleTrack>? subtitles;
  final List<VideoQuality>? qualities;
  final VideoQuality? currentQuality;
  final double? dragPosition;
  final ValueChanged<double>? onDragChanged;
  final ValueChanged<double>? onDragEnd;
  final VoidCallback? onEnterFullscreen;
  final VoidCallback? onExitFullscreen;
  final VoidCallback? onMiniPlayerPressed;
  final VoidCallback? onNextEpisode;
  final VoidCallback? onEpisodesPressed;
  final VoidCallback? onAudioSubtitlesPressed;
  final VoidCallback? onSpeedPressed;
  final VoidCallback? onSettingsPressed;
  final VoidCallback? onQualityPressed;
  final VoidCallback? onLockPressed;
  final ValueNotifier<double>? brightnessListenable;

  const MobilePlayerChrome({
    super.key,
    required this.controller,
    required this.isFullScreen,
    this.isLive = false,
    this.styling,
    this.messages,
    this.visibility,
    this.playback,
    this.chapters,
    this.onAnalyticsEvent,
    this.title,
    this.viewerCount,
    this.currentEpisode,
    this.episodes,
    this.audioTracks,
    this.subtitles,
    this.qualities,
    this.currentQuality,
    this.dragPosition,
    this.onDragChanged,
    this.onDragEnd,
    this.onEnterFullscreen,
    this.onExitFullscreen,
    this.onMiniPlayerPressed,
    this.onNextEpisode,
    this.onEpisodesPressed,
    this.onAudioSubtitlesPressed,
    this.onSpeedPressed,
    this.onSettingsPressed,
    this.onQualityPressed,
    this.onLockPressed,
    this.brightnessListenable,
  });

  @override
  Widget build(BuildContext context) {
    final textDirection =
        messages?.resolveTextDirection(context) ??
        Directionality.maybeOf(context) ??
        TextDirection.ltr;
    final isRtl = textDirection == TextDirection.rtl;
    final effectiveVisibility = visibility ?? const PlayerVisibilityConfig();

    return Directionality(
      textDirection: textDirection,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Phone chrome stays up while either side is still at least 100px.
          final short =
              constraints.maxHeight < 120 || constraints.maxWidth < 100;
          final large = isFullScreen && constraints.maxWidth >= 500;
          final showTopBar = constraints.maxHeight >= 95;
          final showCenterTransport = constraints.maxHeight >= 55;
          final showBottomBar = !short;
          final inset = large ? 24.0 : (constraints.maxWidth < 120 ? 4.0 : 8.0);

          return Stack(
            fit: StackFit.expand,
            children: [
              const IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        PlayerTokens.scrimTop,
                        Color(0x0005080E),
                        Color(0x0005080E),
                        PlayerTokens.scrimBottom,
                      ],
                      stops: [0.0, 0.3, 0.66, 1.0],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  inset,
                  short ? 2 : (large ? 12 : 4),
                  inset,
                  short ? 2 : (large ? 14 : 8),
                ),
                child: Column(
                  children: [
                    if (showTopBar)
                      MobileTopBar(
                        width: constraints.maxWidth,
                        viewerCount: viewerCount,
                        headline: PlayerChromeUtils.headline(
                          title: title,
                          episodeTitle: currentEpisode?.title,
                        ),
                        isRtl: isRtl,
                        isFullScreen: isFullScreen,
                        isLarge: large,
                        isLive: isLive,
                        styling: styling,
                        messages: messages,
                        visibility: effectiveVisibility,
                        episodes: episodes,
                        audioTracks: audioTracks,
                        subtitles: subtitles,
                        onExitFullscreen: onExitFullscreen,
                        onNextEpisode: onNextEpisode,
                        onEpisodesPressed: onEpisodesPressed,
                        onMiniPlayerPressed: onMiniPlayerPressed,
                        onAudioSubtitlesPressed: onAudioSubtitlesPressed,
                        onSettingsPressed: onSettingsPressed,
                        onLockPressed: onLockPressed,
                      ),
                    if (showCenterTransport)
                      Expanded(
                        child: MobileCenterTransport(
                          controller: controller,
                          styling: styling,
                          messages: messages,
                          visibility: effectiveVisibility,
                          isLive: isLive,
                          compact: !large,
                          mirrored:
                              (playback?.mirrorProgressBarInRtl ?? false) &&
                              Directionality.of(context) == TextDirection.rtl,
                          onAnalyticsEvent: onAnalyticsEvent,
                        ),
                      )
                    else
                      const Spacer(),
                    if (showBottomBar)
                      MobileBottomBar(
                        controller: controller,
                        isFullScreen: isFullScreen,
                        isLarge: large,
                        isLive: isLive,
                        styling: styling,
                        messages: messages,
                        visibility: effectiveVisibility,
                        playback: playback,
                        chapters: chapters,
                        qualities: qualities,
                        currentQuality: currentQuality,
                        dragPosition: dragPosition,
                        onDragChanged: onDragChanged,
                        onDragEnd: onDragEnd,
                        onAnalyticsEvent: onAnalyticsEvent,
                        onSpeedPressed: onSpeedPressed,
                        onSettingsPressed: onSettingsPressed,
                        onQualityPressed: onQualityPressed,
                        onMiniPlayerPressed: onMiniPlayerPressed,
                        onEnterFullscreen: onEnterFullscreen,
                        onExitFullscreen: onExitFullscreen,
                      ),
                  ],
                ),
              ),
              // Only where it fits between the top and bottom rows.
              if (constraints.maxHeight >= 260 &&
                  effectiveVisibility.showBrightnessSlider &&
                  brightnessListenable != null)
                Positioned(
                  right: 8,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: MobileBrightnessSlider(
                      brightnessListenable: brightnessListenable!,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Phone top row: back, title, then the actions that have data.
class MobileTopBar extends StatelessWidget {
  /// Width of the player, not of the screen.
  final double width;
  final String headline;
  final bool isRtl;
  final bool isFullScreen;
  final bool isLarge;
  final bool isLive;
  final String? viewerCount;
  final PlayerStyleConfig? styling;
  final PlayerTextConfig? messages;
  final PlayerVisibilityConfig visibility;
  final List<VideoEpisode>? episodes;
  final List<AudioTrack>? audioTracks;
  final List<SubtitleTrack>? subtitles;
  final VoidCallback? onExitFullscreen;
  final VoidCallback? onNextEpisode;
  final VoidCallback? onEpisodesPressed;
  final VoidCallback? onMiniPlayerPressed;
  final VoidCallback? onAudioSubtitlesPressed;
  final VoidCallback? onSettingsPressed;
  final VoidCallback? onLockPressed;

  const MobileTopBar({
    super.key,
    required this.width,
    required this.headline,
    required this.isRtl,
    required this.isFullScreen,
    required this.isLarge,
    required this.isLive,
    required this.visibility,
    this.viewerCount,
    this.styling,
    this.messages,
    this.episodes,
    this.audioTracks,
    this.subtitles,
    this.onExitFullscreen,
    this.onNextEpisode,
    this.onEpisodesPressed,
    this.onMiniPlayerPressed,
    this.onAudioSubtitlesPressed,
    this.onSettingsPressed,
    this.onLockPressed,
  });

  @override
  Widget build(BuildContext context) {
    final hasTracks =
        (audioTracks?.isNotEmpty ?? false) || (subtitles?.isNotEmpty ?? false);
    final color = styling?.iconColor ?? Colors.white;
    final actions = <Widget>[
      if (visibility.showNextEpisodeButton && onNextEpisode != null)
        MobileRoundIconButton(
          icon: Icons.skip_next_rounded,
          playerIcon: styling?.icons.nextEpisodeIcon,
          color: color,
          tooltip: PlayerTextConfig.orBuiltIn(
            messages,
            rtl: isRtl,
          ).nextEpisodeText,
          onTap: onNextEpisode!,
        ),
      if (visibility.showEpisodesButton &&
          onEpisodesPressed != null &&
          (episodes?.isNotEmpty ?? false))
        MobileRoundIconButton(
          icon: Icons.video_library_outlined,
          playerIcon: styling?.icons.episodesIcon,
          color: color,
          tooltip: PlayerTextConfig.orBuiltIn(
            messages,
            rtl: isRtl,
          ).episodesText,
          onTap: onEpisodesPressed!,
        ),
      if (visibility.showAudioSubtitlesButton &&
          onAudioSubtitlesPressed != null &&
          hasTracks)
        MobileRoundIconButton(
          icon: Icons.closed_caption_outlined,
          playerIcon: styling?.icons.audioSubtitlesIcon,
          color: color,
          tooltip: PlayerTextConfig.orBuiltIn(
            messages,
            rtl: isRtl,
          ).audioAndSubtitlesText,
          onTap: onAudioSubtitlesPressed!,
        ),
      // Casting is wanted at a glance, so it is not only inside the settings.
      if (WatchScope.maybeOf(context) case final session?
          when session.config.cast != null)
        MobileRoundIconButton(
          icon: Icons.cast_rounded,
          color: color,
          tooltip: session.config.messages.resolveFor(context).castText,
          onTap: session.openCastPicker,
        ),
      if (visibility.showSettingsButton && onSettingsPressed != null)
        MobileRoundIconButton(
          icon: Icons.settings_outlined,
          playerIcon: styling?.icons.settingsIcon,
          color: color,
          tooltip: PlayerTextConfig.orBuiltIn(
            messages,
            rtl: isRtl,
          ).playerSettingsText,
          onTap: onSettingsPressed!,
        ),
      if (visibility.showScreenLockButton && onLockPressed != null)
        MobileRoundIconButton(
          icon: Icons.lock_outline_rounded,
          color: color,
          tooltip: PlayerTextConfig.orBuiltIn(
            messages,
            rtl: isRtl,
          ).lockScreenText,
          onTap: onLockPressed!,
        ),
    ];

    return Row(
      children: [
        if (isFullScreen && onExitFullscreen != null)
          MobileRoundIconButton(
            // Material mirrors this arrow in right-to-left layouts.
            icon: Icons.arrow_back_rounded,
            playerIcon: styling?.icons.backIcon,
            color: color,
            tooltip: PlayerTextConfig.orBuiltIn(messages, rtl: isRtl).backText,
            onTap: onExitFullscreen!,
          ),
        if (isLive && visibility.showLiveBadge)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: PlayerTokens.live,
              borderRadius: BorderRadius.circular(7),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox.square(
                  dimension: 6,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  messages?.liveText ?? 'LIVE',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: visibility.showTitle
              ? Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text(
                    headline,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: styling?.textColor ?? Colors.white,
                      fontSize: isLarge ? 15 : 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
        if (viewerCount?.isNotEmpty ?? false)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                PlayerIcon.resolve(
                  context,
                  icon: styling?.icons.viewerCountIcon,
                  fallbackIcon: Icons.remove_red_eye_outlined,
                  defaultColor: color,
                  defaultSize: 14,
                ),
                const SizedBox(width: 4),
                Text(
                  viewerCount!,
                  style: TextStyle(
                    color: styling?.textColor ?? Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        // Many actions on a narrow phone scroll instead of overflowing.
        Flexible(
          flex: 0,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: width * 0.55),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(mainAxisSize: MainAxisSize.min, children: actions),
            ),
          ),
        ),
      ],
    );
  }
}

/// Phone center transport. Play taps pass through to the player gesture.
class MobileCenterTransport extends StatelessWidget {
  final VideoPlayerController controller;
  final PlayerStyleConfig? styling;
  final PlayerTextConfig? messages;
  final PlayerVisibilityConfig visibility;
  final bool isLive;
  final bool compact;

  /// The timeline runs right to left, so rewind sits on the right.
  final bool mirrored;
  final void Function(String event, Map<String, dynamic> data)?
  onAnalyticsEvent;

  const MobileCenterTransport({
    super.key,
    required this.controller,
    required this.visibility,
    required this.isLive,
    required this.compact,
    this.mirrored = false,
    this.styling,
    this.messages,
    this.onAnalyticsEvent,
  });

  @override
  Widget build(BuildContext context) {
    final showSkip = visibility.showSkipButtons && !isLive;
    final diameter = compact ? 46.0 : 54.0;
    final gap = compact ? 26.0 : 48.0;
    final skip = visibility.skipDuration;

    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        // Rewind stays on the left in every language, unless the developer
        // mirrors the timeline: then it moves to the right with it.
        child: Row(
          mainAxisSize: MainAxisSize.min,
          textDirection: mirrored ? TextDirection.rtl : TextDirection.ltr,
          children: [
            if (showSkip)
              MobileSkipButton(
                skipDuration: skip,
                forward: false,
                diameter: diameter,
                styling: styling,
                tooltip: messages?.skipBackwardText ?? 'Back',
                onTap: () => _seek(-skip),
              ),
            if (visibility.showCenterPlayPause) ...[
              SizedBox(width: gap),
              MobilePlayIcon(
                controller: controller,
                styling: styling,
                compact: compact,
                onAnalyticsEvent: onAnalyticsEvent,
              ),
              SizedBox(width: gap),
            ],
            if (showSkip)
              MobileSkipButton(
                skipDuration: skip,
                forward: true,
                diameter: diameter,
                styling: styling,
                tooltip: messages?.skipForwardText ?? 'Forward',
                onTap: () => _seek(skip),
              ),
          ],
        ),
      ),
    );
  }

  void _seek(Duration delta) {
    final target = PlayerChromeUtils.clampSeek(
      position: controller.value.position,
      duration: controller.value.duration,
      delta: delta,
    );
    controller.seekTo(target);
    onAnalyticsEvent?.call(PlayerEvents.videoSeek, {
      PlayerEvents.paramToPosition: target.inSeconds,
    });
  }
}

/// Phone play button. Pointers pass through so the video gesture stays in charge.
class MobilePlayIcon extends StatelessWidget {
  final VideoPlayerController controller;
  final PlayerStyleConfig? styling;
  final bool compact;
  final void Function(String event, Map<String, dynamic> data)?
  onAnalyticsEvent;

  const MobilePlayIcon({
    super.key,
    required this.controller,
    required this.compact,
    this.styling,
    this.onAnalyticsEvent,
  });

  @override
  Widget build(BuildContext context) {
    final diameter = compact ? 60.0 : 70.0;
    return ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            final playing = value.isPlaying;
            playing ? pausePlayback(controller) : resumePlayback(controller);
            onAnalyticsEvent?.call(
              playing ? PlayerEvents.videoPaused : PlayerEvents.videoPlayed,
              {PlayerEvents.paramPosition: value.position.inSeconds},
            );
          },
          child: Container(
            width: diameter,
            height: diameter,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: styling?.centerButtonColor ?? Colors.white,
              shape: BoxShape.circle,
            ),
            child: PlayerIcon.resolve(
              context,
              icon: value.isPlaying
                  ? styling?.icons.pauseIcon
                  : styling?.icons.playIcon,
              fallbackIcon: value.isPlaying
                  ? Icons.pause_rounded
                  : Icons.play_arrow_rounded,
              defaultColor: styling?.centerIconColor ?? PlayerTokens.ink,
              defaultSize: diameter * 0.44,
            ),
          ),
        );
      },
    );
  }
}

/// Phone skip circle.
class MobileSkipButton extends StatelessWidget {
  final bool forward;
  final double diameter;
  final String tooltip;
  final VoidCallback onTap;
  final Duration skipDuration;
  final PlayerStyleConfig? styling;

  const MobileSkipButton({
    super.key,
    required this.forward,
    required this.diameter,
    required this.tooltip,
    required this.onTap,
    this.skipDuration = const Duration(seconds: 10),
    this.styling,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: PlayerGlass(
          blurred: styling?.useGlassmorphicControls ?? true,
          borderRadius: BorderRadius.circular(diameter / 2),
          width: diameter,
          height: diameter,
          child: Center(
            child: PlayerIcon.resolve(
              context,
              icon: forward
                  ? styling?.icons.skipForwardIcon
                  : styling?.icons.skipBackwardIcon,
              fallbackIcon: PlayerGlyphIcon.skipIcon(
                skipDuration,
                forward: forward,
              ),
              defaultColor: styling?.iconColor ?? Colors.white,
              defaultSize: diameter * 0.54,
            ),
          ),
        ),
      ),
    );
  }
}

/// Phone bottom bar: time, progress, speed and quality chips, fullscreen.
class MobileBottomBar extends StatelessWidget {
  final VideoPlayerController controller;
  final bool isFullScreen;
  final bool isLarge;
  final bool isLive;
  final PlayerStyleConfig? styling;
  final PlayerTextConfig? messages;
  final PlayerVisibilityConfig visibility;
  final PlayerPlaybackConfig? playback;
  final List<VideoChapter>? chapters;
  final List<VideoQuality>? qualities;
  final VideoQuality? currentQuality;
  final double? dragPosition;
  final ValueChanged<double>? onDragChanged;
  final ValueChanged<double>? onDragEnd;
  final void Function(String event, Map<String, dynamic> data)?
  onAnalyticsEvent;
  final VoidCallback? onSpeedPressed;
  final VoidCallback? onSettingsPressed;
  final VoidCallback? onQualityPressed;
  final VoidCallback? onMiniPlayerPressed;
  final VoidCallback? onEnterFullscreen;
  final VoidCallback? onExitFullscreen;

  const MobileBottomBar({
    super.key,
    required this.controller,
    required this.isFullScreen,
    required this.isLarge,
    required this.isLive,
    required this.visibility,
    this.styling,
    this.messages,
    this.playback,
    this.chapters,
    this.qualities,
    this.currentQuality,
    this.dragPosition,
    this.onDragChanged,
    this.onDragEnd,
    this.onAnalyticsEvent,
    this.onSpeedPressed,
    this.onSettingsPressed,
    this.onQualityPressed,
    this.onMiniPlayerPressed,
    this.onEnterFullscreen,
    this.onExitFullscreen,
  });

  static String _clock(Duration time) {
    final label = PlayerChromeUtils.clockLabel(time);
    return label.isEmpty ? '0:00' : label;
  }

  @override
  Widget build(BuildContext context) {
    final color = styling?.iconColor ?? Colors.white;
    final textColor = styling?.textColor ?? Colors.white;
    // Media controls keep left-to-right order in every language unless the
    // developer asks for a mirrored bar.
    final isRtl =
        (playback?.mirrorProgressBarInRtl ?? false) &&
        Directionality.of(context) == TextDirection.rtl;
    final timeStyle =
        styling?.timeTextStyle ??
        const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          fontFeatures: [FontFeature.tabularFigures()],
        );
    final height = styling?.bottomBarHeight ?? (isLarge ? 52.0 : 44.0);
    final radius = BorderRadius.circular(isLarge ? 16 : 14);
    final showProgress = visibility.showProgressBar && !isLive;
    final quality =
        currentQuality ??
        ((qualities?.isNotEmpty ?? false) ? qualities!.first : null);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final showSpeed =
            !isLive &&
            visibility.showSpeedButton &&
            onSpeedPressed != null &&
            width >= 280;
        final showQuality =
            isLarge &&
            visibility.showSettingsButton &&
            onSettingsPressed != null &&
            quality != null;
        final showMiniPlayer =
            visibility.showMiniPlayerButton &&
            onMiniPlayerPressed != null &&
            !isFullScreen &&
            width >= 340;
        final onFullscreen = isFullScreen
            ? onExitFullscreen
            : onEnterFullscreen;

        return SizedBox(
          height: height,
          child: Directionality(
            textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Behind the row, so the seek preview is not clipped.
                Positioned.fill(
                  child: PlayerGlass(
                    blurred: styling?.useGlassmorphicControls ?? true,
                    color: styling?.controlsBackgroundColor,
                    borderRadius: radius,
                  ),
                ),
                Positioned.fill(
                  child: ValueListenableBuilder<VideoPlayerValue>(
                    valueListenable: controller,
                    builder: (context, value, _) {
                      return Row(
                        children: [
                          const SizedBox(width: 12),
                          if (visibility.showTimeDisplay && !isLive)
                            Text.rich(
                              TextSpan(
                                text: _clock(value.position),
                                children: [
                                  if (width >= 340)
                                    TextSpan(
                                      text: ' / ${_clock(value.duration)}',
                                      style: TextStyle(
                                        color: textColor.withValues(
                                          alpha: 0.55,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              textDirection: TextDirection.ltr,
                              style: timeStyle.copyWith(color: textColor),
                            ),
                          if (showProgress)
                            Expanded(
                              child: AdaptiveProgressBar(
                                controller: controller,
                                dragPosition: dragPosition,
                                onDragChanged: onDragChanged ?? (_) {},
                                onDragEnd: onDragEnd ?? (_) {},
                                styling: styling,
                                chapters: chapters,
                                playback: playback,
                                messages: messages,
                                onAnalyticsEvent: onAnalyticsEvent,
                                padding: EdgeInsets.zero,
                              ),
                            )
                          else if (isLive)
                            // The stream's past, and the live tag, in the bar.
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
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
                          if (showSpeed)
                            PlayerBarChip(
                              label: PlayerChromeUtils.playbackRateLabel(
                                value.playbackSpeed,
                              ),
                              tooltip: messages?.playbackSpeedText ?? 'Speed',
                              color: color,
                              onTap: onSpeedPressed,
                            ),
                          if (showQuality)
                            PlayerBarChip(
                              label: quality.title,
                              tooltip: messages?.qualityText ?? 'Quality',
                              color: color,
                              onTap: onQualityPressed ?? onSettingsPressed,
                            ),
                          if (showMiniPlayer)
                            PlayerBarButton(
                              size: 44,
                              tooltip: messages?.miniPlayerText ?? 'Miniplayer',
                              onTap: onMiniPlayerPressed,
                              child: PlayerIcon.resolve(
                                context,
                                icon: styling?.icons.miniPlayerIcon,
                                fallbackIcon:
                                    Icons.picture_in_picture_alt_rounded,
                                defaultColor: color,
                                defaultSize: 20,
                              ),
                            ),
                          if (visibility.showFullscreenButton &&
                              onFullscreen != null)
                            PlayerBarButton(
                              size: 44,
                              tooltip: isFullScreen
                                  ? (messages?.exitFullscreenText ??
                                        'Exit Fullscreen')
                                  : (messages?.fullscreenText ?? 'Fullscreen'),
                              onTap: onFullscreen,
                              child: PlayerIcon.resolve(
                                context,
                                icon: isFullScreen
                                    ? styling?.icons.exitFullscreenIcon
                                    : styling?.icons.fullscreenIcon,
                                fallbackIcon: isFullScreen
                                    ? Icons.fullscreen_exit_rounded
                                    : Icons.fullscreen_rounded,
                                defaultColor: color,
                                defaultSize: 20,
                              ),
                            ),
                          const SizedBox(width: 4),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Phone top-bar icon in a 44px target.
class MobileRoundIconButton extends StatelessWidget {
  final IconData icon;
  final PlayerIcon? playerIcon;
  final Color color;
  final String tooltip;
  final VoidCallback onTap;

  const MobileRoundIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.playerIcon,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return PlayerBarButton(
      size: 44,
      tooltip: tooltip,
      onTap: onTap,
      child: PlayerIcon.resolve(
        context,
        icon: playerIcon,
        fallbackIcon: icon,
        defaultColor: color,
        defaultSize: 22,
      ),
    );
  }
}

/// Phone brightness slider. The dimmer itself lives on the player stack.
class MobileBrightnessSlider extends StatelessWidget {
  final ValueNotifier<double> brightnessListenable;

  const MobileBrightnessSlider({super.key, required this.brightnessListenable});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<double>(
      valueListenable: brightnessListenable,
      builder: (context, value, _) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const PlayerGlyphIcon(
              Icons.wb_sunny_rounded,
              color: Colors.white,
              size: 14,
            ),
            const SizedBox(height: 4),
            SizedBox(
              width: 22,
              height: 88,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: RotatedBox(
                  quarterTurns: 3,
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 2,
                      activeTrackColor: Colors.white,
                      inactiveTrackColor: Colors.white24,
                      thumbColor: Colors.white,
                      overlayShape: SliderComponentShape.noOverlay,
                      thumbShape: const RoundSliderThumbShape(
                        enabledThumbRadius: 5,
                      ),
                    ),
                    child: Slider(
                      value: value.clamp(0.15, 1.0),
                      min: 0.15,
                      max: 1.0,
                      onChanged: (next) => brightnessListenable.value = next,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
