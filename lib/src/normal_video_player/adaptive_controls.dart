import 'dart:async';

import 'package:flutter/services.dart';

import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants/player_events.dart';
import '../core/utils/player_rules.dart';
import '../youtube_player/models/youtube_player_config.dart';
import 'mixins/adaptive_player_gestures_mixin.dart';
import 'mixins/adaptive_player_subtitles_sync_mixin.dart';
import 'mixins/adaptive_player_visibility_mixin.dart';
import 'models/video_config.dart';
import 'utils/live_playback.dart';
import 'utils/open_menu_registry.dart';
import 'utils/initialized_registry.dart';
import 'utils/adaptive_player_keyboard_handler.dart';
import 'utils/subtitle_parser.dart';
import 'utils/video_player_web_safe.dart';
import 'utils/player_surface_tier.dart';
import 'widgets/adaptive_buffering_indicator.dart';
import 'widgets/adaptive_controls_layer.dart';
import 'watch/player_custom_buttons.dart';
import 'watch/ad_screen.dart';
import 'watch/watch_overlays.dart';
import 'watch/watch_scope.dart';
import 'watch/watermark_layer.dart';
import 'widgets/next_episode_prompt.dart';
import 'widgets/adaptive_seek_feedback_overlay.dart';
import 'widgets/adaptive_subtitle_layer.dart';
import 'widgets/adaptive_video_surface.dart';
import 'widgets/adaptive_volume_hud_overlay.dart';
import '../core/widgets/player_glyphs.dart';

export 'widgets/adaptive_controls_layer.dart';

class BaseAdaptiveVideoPlayer extends StatefulWidget {
  final VideoPlayerController controller;
  final bool showControls;
  final bool isFullScreen;
  final AdaptiveControlsBuilder? controlsBuilder;
  final SubtitleBuilder? subtitleBuilder;
  final PlayerStyleConfig? styling;
  final PlayerTextConfig? messages;
  final PlayerVisibilityConfig? visibility;
  final void Function(String event, Map<String, dynamic> data)?
  onAnalyticsEvent;
  final List<VideoQuality>? qualities;
  final VideoQuality? currentQuality;
  final void Function(VideoQuality)? onQualitySelected;
  final List<SubtitleTrack>? subtitles;
  final SubtitleTrack? currentSubtitleTrack;
  final void Function(SubtitleTrack?)? onSubtitleSelected;
  final List<SubtitleItem>? parsedSubtitles;
  final List<VideoChapter>? chapters;
  final bool isLive;
  final String? viewerCount;
  final VoidCallback? onEnterFullscreen;
  final VoidCallback? onExitFullscreen;
  final VoidCallback? onMiniPlayerPressed;
  final PlayerPlaybackConfig? playback;
  final String? title;
  final List<VideoEpisode>? episodes;
  final VideoEpisode? currentEpisode;
  final void Function(VideoEpisode)? onEpisodeSelected;
  final VoidCallback? onNextEpisode;
  final List<AudioTrack>? audioTracks;
  final AudioTrack? currentAudioTrack;
  final void Function(AudioTrack)? onAudioTrackSelected;

  const BaseAdaptiveVideoPlayer({
    super.key,
    required this.controller,
    this.showControls = true,
    this.isFullScreen = false,
    this.controlsBuilder,
    this.subtitleBuilder,
    this.styling,
    this.messages,
    this.visibility,
    this.playback,
    this.onAnalyticsEvent,
    this.qualities,
    this.currentQuality,
    this.onQualitySelected,
    this.subtitles,
    this.currentSubtitleTrack,
    this.onSubtitleSelected,
    this.parsedSubtitles,
    this.chapters,
    this.isLive = false,
    this.viewerCount,
    this.onEnterFullscreen,
    this.onExitFullscreen,
    this.onMiniPlayerPressed,
    this.title,
    this.episodes,
    this.currentEpisode,
    this.onEpisodeSelected,
    this.onNextEpisode,
    this.audioTracks,
    this.currentAudioTrack,
    this.onAudioTrackSelected,
  });

  @override
  State<BaseAdaptiveVideoPlayer> createState() =>
      _BaseAdaptiveVideoPlayerState();
}

class _BaseAdaptiveVideoPlayerState extends State<BaseAdaptiveVideoPlayer>
    with
        AdaptivePlayerVisibilityMixin,
        AdaptivePlayerGesturesMixin,
        AdaptivePlayerSubtitlesSyncMixin {
  final FocusNode _focusNode = FocusNode();
  final ValueNotifier<double> _brightness = ValueNotifier<double>(1);

  // Kept per video, not per widget: fullscreen and the mini player build the
  // controls again for a video that was already reported.
  static final Expando<bool> _endedSent = Expando<bool>();
  static final Expando<double> _speed = Expando<double>();
  bool _screenLocked = false;
  bool _wasCovered = false;

  // Per video, so fullscreen does not bring a dismissed prompt back.
  static final Expando<bool> _creditsDismissed = Expando<bool>();

  // How far the "next" countdown got, kept across menus and fullscreen.
  static final Expando<double> _countdown = Expando<double>();

  bool get _countsDown =>
      (widget.playback?.nextEpisodeCountdown ?? Duration.zero) > Duration.zero;

  /// Once the viewer or the countdown has moved on, it must not do so again.
  void _goNext() {
    if (_countsDown) {
      setState(() => _creditsDismissed[widget.controller] = true);
    }
    widget.onNextEpisode?.call();
  }

  /// The last 20 seconds, when the next episode is offered.
  bool _nearEnd = false;

  bool _isNearEnd() {
    final value = widget.controller.value;
    return value.isInitialized &&
        value.duration > Duration.zero &&
        value.duration - value.position <= const Duration(seconds: 20);
  }

  AdaptivePlayerKeyboardHandler get _keyboardHandler =>
      AdaptivePlayerKeyboardHandler(
        controller: widget.controller,
        isLive: widget.isLive,
        isFullScreen: widget.isFullScreen,
        onTogglePlay: _togglePlay,
        onSeek: (dir) => triggerSeekFeedback(dir, startHideTimer),
        onSeeked: reportSkip,
        skipDuration:
            widget.visibility?.skipDuration ?? const Duration(seconds: 10),
        onVolumeChanged: showVolumeFeedback,
        onEnterFullscreen: widget.onEnterFullscreen,
        onExitFullscreen: widget.onExitFullscreen,
        // The arrows follow the timeline, which runs left to right unless the
        // developer mirrors it.
        textDirection: (widget.playback?.mirrorProgressBarInRtl ?? false)
            ? widget.messages?.resolveTextDirection(context) ??
                  Directionality.of(context)
            : TextDirection.ltr,
      );

  PlayerTextConfig get _messages => PlayerTextConfig.orBuiltIn(
    widget.messages,
    rtl: Directionality.maybeOf(context) == TextDirection.rtl,
  );

  /// Counts up to ask the controls to close their open menus.
  final ValueNotifier<int> _closeMenus = ValueNotifier<int>(0);

  void _askMenusToClose() => _closeMenus.value++;

  /// No settings button when there is nothing to put in its menu. A phone also
  /// keeps your own buttons there.
  PlayerVisibilityConfig? _visibility({required bool phone}) {
    final visibility = widget.visibility ?? const PlayerVisibilityConfig();
    final hasMenu =
        (phone && PlayerCustomButtons.of(context).isNotEmpty) ||
        (visibility.showQualitySetting &&
            (widget.qualities?.isNotEmpty ?? false)) ||
        (visibility.showSubtitlesSetting &&
            (widget.subtitles?.isNotEmpty ?? false));
    return hasMenu
        ? widget.visibility
        : visibility.copyWith(showSettingsButton: false);
  }

  @override
  void initState() {
    super.initState();
    startHideTimer();

    _speed[widget.controller] ??= widget.controller.value.playbackSpeed;
    widget.controller.addListener(_videoListener);
    _reportInitialized();
    _showCurrentSubtitle();
    _nearEnd = _isNearEnd();
  }

  /// A paused video does not tick, so the line under the current position is
  /// read here when these controls appear or the subtitle file changes.
  void _showCurrentSubtitle() {
    if (!widget.isLive) updateSubtitle(widget.controller.value.position);
  }

  void _reportInitialized() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && initializedReported[widget.controller] != true) {
        initializedReported[widget.controller] = true;
        widget.onAnalyticsEvent?.call('video_initialized', {
          'duration': eventDurationSeconds(
            widget.controller.value.duration,
            isLive: widget.isLive,
          ),
        });
      }
    });
  }

  void _togglePlay() {
    if (_screenLocked) return;
    final isPlaying = widget.controller.value.isPlaying;
    if (isPlaying) {
      pausePlayback(widget.controller);
      widget.onAnalyticsEvent?.call('video_paused', {
        'position': widget.controller.value.position.inSeconds,
      });
    } else {
      resumePlayback(widget.controller);
      widget.onAnalyticsEvent?.call('video_played', {
        'position': widget.controller.value.position.inSeconds,
      });
    }
    setState(() => controlsVisible = true);
    startHideTimer();
  }

  TapDownDetails? _lastTapDownDetails;

  void _handleSingleTap() {
    if (_screenLocked) {
      setState(() => controlsVisible = !controlsVisible);
      if (controlsVisible) startHideTimer();
      return;
    }
    _focusNode.requestFocus();
    final enableClickToPlay = widget.visibility?.clickToPlayPause ?? true;

    if (!enableClickToPlay) {
      toggleControls();
      return;
    }

    final isMouse =
        _lastTapDownDetails?.kind == PointerDeviceKind.mouse ||
        _lastTapDownDetails?.kind == PointerDeviceKind.trackpad ||
        (_lastTapDownDetails?.kind != PointerDeviceKind.touch &&
            _lastTapDownDetails?.kind != PointerDeviceKind.stylus &&
            (kIsWeb ||
                defaultTargetPlatform == TargetPlatform.windows ||
                defaultTargetPlatform == TargetPlatform.macOS ||
                defaultTargetPlatform == TargetPlatform.linux));

    final isPlaying = widget.controller.value.isPlaying;

    if (isMouse) {
      // With mouse (web & desktop): 1 click plays if paused, closes/pauses if open (playing).
      if (isPlaying) {
        pausePlayback(widget.controller);
        widget.onAnalyticsEvent?.call('video_paused', {
          'position': widget.controller.value.position.inSeconds,
        });
        setState(() => controlsVisible = true);
        hideTimer?.cancel();
      } else {
        final pos = widget.controller.value.position;
        final dur = widget.controller.value.duration;
        if (pos >= dur && dur > Duration.zero) {
          widget.controller.seekTo(Duration.zero);
        }
        resumePlayback(widget.controller);
        widget.onAnalyticsEvent?.call('video_played', {
          'position': widget.controller.value.position.inSeconds,
        });
        startHideTimer();
      }
      return;
    }

    // On touch screens (mobile/tablet):
    // On a live stream a tap on the picture only shows or hides the controls,
    // as broadcast players do; pausing is left to the pause button.
    if (widget.isLive) {
      setState(() => controlsVisible = !controlsVisible);
      if (controlsVisible) startHideTimer();
      return;
    }

    if (isPlaying) {
      if (controlsVisible) {
        // If controls were already open, 1 tap closes (pauses) video playback
        pausePlayback(widget.controller);
        widget.onAnalyticsEvent?.call('video_paused', {
          'position': widget.controller.value.position.inSeconds,
        });
        hideTimer?.cancel();
      } else {
        // If controls were hidden, 1 tap opens controls
        setState(() => controlsVisible = true);
        startHideTimer();
      }
    } else {
      // If video is paused, 1 tap plays video and closes controls
      final pos = widget.controller.value.position;
      final dur = widget.controller.value.duration;
      if (pos >= dur && dur > Duration.zero) {
        widget.controller.seekTo(Duration.zero);
      }
      resumePlayback(widget.controller);
      widget.onAnalyticsEvent?.call('video_played', {
        'position': widget.controller.value.position.inSeconds,
      });
      startHideTimer();
    }
  }

  /// Watched on the video itself, so every speed menu is covered.
  void _reportSpeedChange() {
    final speed = widget.controller.value.playbackSpeed;
    final seen = _speed[widget.controller];
    if (seen == speed ||
        AdaptivePlayerGesturesMixin.heldAt2x[widget.controller] == true) {
      return;
    }
    _speed[widget.controller] = speed;
    if (seen != null) {
      widget.onAnalyticsEvent?.call(PlayerEvents.speedChanged, {
        PlayerEvents.paramSpeed: speed,
      });
    }
  }

  void _videoListener() {
    _reportSpeedChange();
    if (widget.isLive) return;
    final position = widget.controller.value.position;
    final duration = widget.controller.value.duration;

    final nearEnd = _isNearEnd();
    if (!nearEnd && duration > Duration.zero) {
      _creditsDismissed[widget.controller] = false;
      _countdown[widget.controller] = null;
    }
    if (nearEnd != _nearEnd && mounted) {
      setState(() => _nearEnd = nearEnd);
    }

    if (position >= duration && duration.inMilliseconds > 0) {
      if (_endedSent[widget.controller] != true) {
        _endedSent[widget.controller] = true;
        widget.onAnalyticsEvent?.call('video_ended', {});
      }
    } else {
      _endedSent[widget.controller] = false;
    }

    updateSubtitle(position);
  }

  @override
  void didUpdateWidget(BaseAdaptiveVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      try {
        oldWidget.controller.removeListener(_videoListener);
      } catch (_) {}
      try {
        widget.controller.addListener(_videoListener);
      } catch (_) {}
      _speed[widget.controller] ??= widget.controller.value.playbackSpeed;
      _reportInitialized();
      _nearEnd = _isNearEnd();
    }
    if (oldWidget.controller != widget.controller ||
        oldWidget.parsedSubtitles != widget.parsedSubtitles) {
      _showCurrentSubtitle();
    }
  }

  @override
  void dispose() {
    // These controls can go away with a menu still open.
    final menu = openMenuOf(widget.controller);
    final ours = _askMenusToClose;
    if (menu.value == ours) {
      scheduleMicrotask(() {
        if (menu.value == ours) menu.value = null;
      });
    }
    try {
      widget.controller.removeListener(_videoListener);
    } catch (_) {}
    disposeVisibilityTimer();
    disposeGesturesTimers();
    _focusNode.dispose();
    _closeMenus.dispose();
    _brightness.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final watch = WatchScope.maybeOf(context);
    final poster = watch?.config.poster;
    final watermark = watch?.config.watermark;

    return LayoutBuilder(
      builder: (context, constraints) {
        final tier = playerSurfaceTierOf(
          context,
          Size(constraints.maxWidth, constraints.maxHeight),
        );
        final mobileChrome = tier == PlayerSurfaceTier.phone;
        final compactSubtitles =
            mobileChrome &&
            controlsVisible &&
            widget.showControls &&
            constraints.maxHeight < 300;
        final canOffer =
            widget.showControls &&
            !widget.isLive &&
            widget.onNextEpisode != null &&
            (widget.visibility?.showNextEpisodePrompt ?? true) &&
            _nearEnd &&
            !_screenLocked &&
            _creditsDismissed[widget.controller] != true &&
            constraints.maxWidth >= 300 &&
            constraints.maxHeight >= 150;
        // A countdown keeps the card on the last frame until it moves on.
        final counting =
            canOffer && _countsDown && !widget.controller.value.isLooping;
        final showEndScreen =
            widget.controlsBuilder == null &&
            (widget.visibility?.showEndScreen ?? true) &&
            !counting;
        final offerNext =
            canOffer && !((watch?.ended ?? false) && showEndScreen);
        // Where the end-of-episode card goes: above the controls while they
        // show, near the bottom corner once they hide.
        final compactPrompt = mobileChrome && constraints.maxHeight < 300;
        final double promptBottom;
        if (!controlsVisible) {
          promptBottom = mobileChrome ? 12 : 20;
        } else if (!mobileChrome) {
          promptBottom = (widget.chapters?.isNotEmpty ?? false) ? 128 : 96;
        } else if (compactPrompt) {
          promptBottom = 56;
        } else {
          promptBottom = widget.isFullScreen && constraints.maxWidth >= 500
              ? 88
              : 68;
        }

        // The screens drawn over the video replace the controls.
        final covered =
            watch != null &&
            WatchOverlays.covers(watch, showEndScreen: showEndScreen);
        // Back from such a screen, the controls leave again on their own.
        if (_wasCovered && !covered) startHideTimer();
        _wasCovered = covered;

        final videoFit = widget.styling?.videoFit ?? BoxFit.contain;
        final isCover = videoFit == BoxFit.cover || videoFit == BoxFit.fill;

        final videoContent = AdaptiveVideoSurface(
          controller: widget.controller,
          subtitleBuilder: widget.subtitleBuilder,
          fit: videoFit,
        );

        final playerContent = Container(
          color: Colors.black,
          width: (widget.isFullScreen || isCover) ? double.infinity : null,
          height: (widget.isFullScreen || isCover) ? double.infinity : null,
          child: Stack(
            fit: (widget.isFullScreen || isCover)
                ? StackFit.expand
                : StackFit.loose,
            alignment: Alignment.center,
            children: [
              Center(
                child: isCover
                    ? SizedBox.expand(child: videoContent)
                    : videoContent,
              ),

              if (poster != null && !(watch?.started ?? true))
                Positioned.fill(
                  child: Image(image: poster, fit: BoxFit.cover),
                ),

              ValueListenableBuilder<double>(
                valueListenable: _brightness,
                builder: (context, brightness, _) {
                  final dim = (1 - brightness).clamp(0.0, 0.85);
                  if (dim <= 0.01) return const SizedBox.shrink();
                  return IgnorePointer(
                    child: ColoredBox(
                      color: Colors.black.withValues(alpha: dim),
                    ),
                  );
                },
              ),

              // Buffering/Loading Indicator Overlay
              AdaptiveBufferingIndicator(
                controller: widget.controller,
                styling: widget.styling,
              ),

              // Visual feedback overlay for Double-Tap seeking (+10s, +20s, +30s...)
              AdaptiveSeekFeedbackOverlay(
                mirrored:
                    (widget.playback?.mirrorProgressBarInRtl ?? false) &&
                    (widget.messages?.resolveTextDirection(context) ??
                            Directionality.of(context)) ==
                        TextDirection.rtl,
                seekDirection: seekDirection,
                seekSeconds: seekSeconds,
                styling: widget.styling,
              ),

              // Sleek Volume HUD Feedback Overlay
              AdaptiveVolumeHudOverlay(
                volume: feedbackVolume,
                isFullScreen: widget.isFullScreen,
                styling: widget.styling,
              ),

              // YouTube-style Hold-to-2x Speed Pill Badge at top-center
              if (isHold2xActive)
                Positioned(
                  top: widget.isFullScreen ? 32 : 14,
                  child: IgnorePointer(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xBF000000),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.messages?.speed2xText ?? '2x',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const PlayerGlyphIcon(
                            Icons.fast_forward_rounded,
                            color: Colors.white,
                            size: 16,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              // Subtitle layer
              AdaptiveSubtitleLayer(
                subtitleText: offerNext && compactPrompt && controlsVisible
                    ? ''
                    : currentSubtitleText,
                bottomOverride: offerNext
                    ? promptBottom +
                          NextEpisodePrompt.heightFor(compact: compactPrompt) +
                          8
                    : null,
                showControls: widget.showControls,
                controlsVisible: controlsVisible,
                isFullScreen: widget.isFullScreen,
                subtitleBuilder: widget.subtitleBuilder,
                styling: widget.styling,
                // With chapters, subtitles also clear the chapter chip.
                compact: compactSubtitles,
                tiny: constraints.maxWidth < 300,
                controlsBottomInset: mobileChrome
                    ? (compactSubtitles ? 54 : 68)
                    : ((widget.chapters?.isNotEmpty ?? false) ? 128 : null),
              ),

              if (widget.showControls)
                Positioned.fill(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapDown: (details) => _lastTapDownDetails = details,
                        onTap: _handleSingleTap,
                        onDoubleTapDown: _screenLocked
                            ? null
                            : (details) =>
                                  handleDoubleTap(details, startHideTimer),
                        onDoubleTap: () {},
                        onLongPressStart: _screenLocked
                            ? null
                            : handleLongPressStart,
                        onLongPressEnd: _screenLocked
                            ? null
                            : handleLongPressEnd,
                        onLongPressCancel: _screenLocked
                            ? null
                            : stopHold2xSpeed,
                      ),
                      AnimatedOpacity(
                        opacity: controlsVisible && !covered ? 1 : 0,
                        duration: const Duration(milliseconds: 250),
                        child: IgnorePointer(
                          ignoring: !controlsVisible,
                          child: widget.controlsBuilder != null
                              ? widget.controlsBuilder!(
                                  context,
                                  widget.controller,
                                  widget.isFullScreen,
                                )
                              : AdaptiveControlsLayer(
                                  controller: widget.controller,
                                  isFullScreen: widget.isFullScreen,
                                  styling: widget.styling,
                                  messages: widget.messages,
                                  visibility: _visibility(phone: mobileChrome),
                                  closeMenus: _closeMenus,
                                  playback: widget.playback,
                                  onAnalyticsEvent: widget.onAnalyticsEvent,
                                  qualities: widget.qualities,
                                  currentQuality: widget.currentQuality,
                                  onQualitySelected: widget.onQualitySelected,
                                  subtitles: widget.subtitles,
                                  currentSubtitleTrack:
                                      widget.currentSubtitleTrack,
                                  onSubtitleSelected: widget.onSubtitleSelected,
                                  parsedSubtitles: widget.parsedSubtitles,
                                  chapters: widget.chapters,
                                  controlsBuilder: widget.controlsBuilder,
                                  subtitleBuilder: widget.subtitleBuilder,
                                  isLive: widget.isLive,
                                  viewerCount: widget.viewerCount,
                                  onEnterFullscreen: widget.onEnterFullscreen,
                                  onExitFullscreen: widget.onExitFullscreen,
                                  onMiniPlayerPressed:
                                      widget.onMiniPlayerPressed,
                                  title: widget.title,
                                  episodes: widget.episodes,
                                  currentEpisode: widget.currentEpisode,
                                  onEpisodeSelected: widget.onEpisodeSelected,
                                  onNextEpisode: widget.onNextEpisode == null
                                      ? null
                                      : _goNext,
                                  audioTracks: widget.audioTracks,
                                  currentAudioTrack: widget.currentAudioTrack,
                                  onAudioTrackSelected:
                                      widget.onAudioTrackSelected,
                                  brightnessListenable: mobileChrome
                                      ? _brightness
                                      : null,
                                  screenLocked: _screenLocked,
                                  onToggleScreenLock: () {
                                    setState(() {
                                      _screenLocked = !_screenLocked;
                                      controlsVisible = true;
                                    });
                                    if (_screenLocked) {
                                      hideTimer?.cancel();
                                    }
                                    startHideTimer();
                                  },
                                  onHideControls: () {
                                    setState(() => controlsVisible = false);
                                    hideTimer?.cancel();
                                  },
                                  onControlsPinnedChanged: (pinned) {
                                    holdControlsOpen = pinned;
                                    openMenuOf(widget.controller).value = pinned
                                        ? _askMenusToClose
                                        : null;
                                    if (pinned) {
                                      hideTimer?.cancel();
                                      if (!controlsVisible) {
                                        setState(() => controlsVisible = true);
                                      }
                                    } else {
                                      startHideTimer();
                                    }
                                  },
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (offerNext)
                ValueListenableBuilder<Object?>(
                  // Hidden while a menu is open.
                  valueListenable: openMenuOf(widget.controller),
                  builder: (context, openMenu, _) {
                    if (openMenu != null) return const SizedBox.shrink();
                    final messages = widget.messages;
                    final direction =
                        messages?.resolveTextDirection(context) ??
                        Directionality.maybeOf(context) ??
                        TextDirection.ltr;
                    final isRtl = direction == TextDirection.rtl;
                    final side = mobileChrome ? 12.0 : 20.0;
                    return Positioned(
                      bottom: promptBottom,
                      left: isRtl ? side : null,
                      right: isRtl ? null : side,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: constraints.maxWidth - side * 2,
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: ValueListenableBuilder<VideoPlayerValue>(
                            valueListenable: widget.controller,
                            builder: (context, value, _) {
                              final text = PlayerTextConfig.orBuiltIn(
                                messages,
                                rtl: isRtl,
                              );
                              final ended =
                                  value.duration > Duration.zero &&
                                  value.position >= value.duration;
                              // It waits with a paused or loading video. One
                              // shorter than the card's 20 seconds counts only
                              // after it ends.
                              final running =
                                  !(watch?.holding ?? false) &&
                                  !(watch?.castPickerOpen ?? false) &&
                                  (ended ||
                                      (value.isPlaying &&
                                          !value.isBuffering &&
                                          value.duration >
                                              const Duration(seconds: 20)));
                              final video = widget.controller;
                              return NextEpisodePrompt(
                                key: ObjectKey(video),
                                nextLabel: text.nextEpisodeText,
                                creditsLabel: text.watchCreditsText,
                                textDirection: direction,
                                compact: compactPrompt,
                                countdown: counting
                                    ? widget.playback?.nextEpisodeCountdown
                                    : null,
                                running: running,
                                progress: _countdown[video] ?? 0,
                                onProgress: (progress) {
                                  if (_isNearEnd()) {
                                    _countdown[video] = progress;
                                  }
                                },
                                onCountdownEnd: _goNext,
                                onNext: _goNext,
                                onWatchCredits: () => setState(
                                  () => _creditsDismissed[video] = true,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    );
                  },
                ),
              if (watch != null &&
                  widget.showControls &&
                  watch.introVisible &&
                  !watch.holding &&
                  !_screenLocked)
                PositionedDirectional(
                  bottom: promptBottom,
                  end: mobileChrome ? 12 : 20,
                  child: WatchButton(
                    label: _messages.skipIntroText,
                    icon: Icons.skip_next_rounded,
                    solid: true,
                    onPressed: watch.skipIntro,
                  ),
                ),
              if (watch?.banner != null &&
                  widget.showControls &&
                  !watch!.holding &&
                  !_screenLocked)
                Positioned(
                  left: 24,
                  right: 24,
                  bottom: promptBottom,
                  child: VideoBannerCard(session: watch, messages: _messages),
                ),
              if (watch != null &&
                  (widget.showControls || WatchOverlays.required(watch)))
                Positioned.fill(
                  child: WatchOverlays(
                    session: watch,
                    messages: _messages,
                    isFullScreen: widget.isFullScreen,
                    showEndScreen: showEndScreen,
                    onNext: widget.onNextEpisode == null ? null : _goNext,
                    onExitFullscreen: widget.onExitFullscreen,
                  ),
                ),
              if (watermark != null)
                Positioned.fill(child: WatermarkLayer(watermark: watermark)),
            ],
          ),
        );

        return Focus(
          focusNode: _focusNode,
          autofocus: true,
          onKeyEvent: (node, event) {
            if (_screenLocked) return KeyEventResult.handled;
            // Your cue may have a text field; the shortcuts stay out of it.
            if (watch?.holding ?? false) {
              if (widget.isFullScreen &&
                  event is KeyDownEvent &&
                  event.logicalKey == LogicalKeyboardKey.escape) {
                widget.onExitFullscreen?.call();
                return KeyEventResult.handled;
              }
              return KeyEventResult.ignored;
            }
            // Escape closes an open menu before it leaves fullscreen.
            if (event is KeyDownEvent &&
                event.logicalKey == LogicalKeyboardKey.escape &&
                holdControlsOpen) {
              _closeMenus.value++;
              return KeyEventResult.handled;
            }
            return _keyboardHandler.handleKeyEvent(node, event);
          },
          child: MouseRegion(
            cursor: controlsVisible
                ? SystemMouseCursors.basic
                : SystemMouseCursors.none,
            onHover: (_) {
              startHideTimer();
              if (!controlsVisible) {
                setState(() => controlsVisible = true);
              }
            },
            child: playerContent,
          ),
        );
      },
    );
  }
}
