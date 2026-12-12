import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../core/utils/player_rules.dart';
import '../core/services/native_pip_service.dart';
import '../core/services/screen_protection_service.dart';
import '../youtube_player/models/youtube_player_config.dart';
import 'adaptive_controls.dart';
import 'mixins/normal_player_controller_mixin.dart';
import 'mixins/normal_player_live_reconnect_mixin.dart';
import 'mixins/normal_player_fullscreen_mixin.dart';
import 'mixins/normal_player_pip_mixin.dart';
import '../core/constants/player_events.dart';
import 'mixins/normal_player_playback_resilience_mixin.dart';

import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;

import 'utils/live_dvr_window.dart';
import 'utils/live_playback.dart';
import 'utils/open_menu_registry.dart';
import 'mixins/normal_player_subtitles_mixin.dart';
import 'models/normal_player_display_mode.dart';
import 'models/video_config.dart';
import 'utils/player_surface_tier.dart';
import 'utils/video_player_web_safe.dart';
import 'views/normal_player_view.dart';
import 'watch/watch_scope.dart';
import 'watch/watch_session.dart';
import 'widgets/normal_fullscreen_overlay.dart';
import 'widgets/normal_mini_player_placeholder.dart';
import 'widgets/normal_native_pip_view.dart';
import 'widgets/normal_player_error_widget.dart';
import 'widgets/normal_player_loading_widget.dart';

class NormalVideoPlayer extends StatefulWidget {
  /// Unified configuration model for the normal video player.
  final VideoConfig config;

  /// Creates a [NormalVideoPlayer] directly from a unified [VideoConfig] model.
  const NormalVideoPlayer.fromConfig({super.key, required this.config});

  const NormalVideoPlayer._internal({super.key, required this.config});

  /// Creates a [NormalVideoPlayer].
  ///
  /// Accepts either a unified [config] model or individual parameters for
  /// seamless backwards compatibility.
  factory NormalVideoPlayer({
    Key? key,
    VideoConfig? config,
    String? videoSource,
    bool isFile = false,
    bool isLive = false,
    Uint8List? videoBytes,
    List<VideoQuality>? qualities,
    VideoQuality? initialQuality,
    List<SubtitleTrack>? subtitles,
    SubtitleTrack? initialSubtitle,
    List<VideoChapter>? chapters,
    String? viewerCount,
    PlayerStyleConfig? styling,
    PlayerTextConfig? messages,
    PlayerVisibilityConfig? visibility,
    PlayerPlaybackConfig? playback,
    AdaptiveControlsBuilder? controlsBuilder,
    SubtitleBuilder? subtitleBuilder,
    Widget Function(BuildContext context)? loadingBuilder,
    Widget Function(BuildContext context, String errorMessage)? errorBuilder,
    void Function(String event, Map<String, dynamic> data)? onAnalyticsEvent,
    VideoFileExtension? extension,
    VideoSourceType? sourceType,
    double? aspectRatio,
    bool autoPipOnBackground = true,
  }) {
    if (config != null) {
      return NormalVideoPlayer._internal(key: key, config: config);
    }
    return NormalVideoPlayer._internal(
      key: key,
      config: VideoConfig(
        videoUrl: videoSource ?? '',
        isFile: isFile,
        isLive: isLive,
        videoBytes: videoBytes,
        qualities: qualities,
        initialQuality: initialQuality,
        subtitles: subtitles,
        initialSubtitle: initialSubtitle,
        chapters: chapters,
        viewerCount: viewerCount,
        controlsBuilder: controlsBuilder,
        subtitleBuilder: subtitleBuilder,
        loadingBuilder: loadingBuilder,
        errorBuilder: errorBuilder,
        onAnalyticsEvent: onAnalyticsEvent,
        extension: extension,
        sourceType: sourceType,
        aspectRatio: aspectRatio,
        autoPipOnBackground: autoPipOnBackground,
        playerConfig: YouTubePlayerConfig(
          style: styling ?? const PlayerStyleConfig(),
          text: messages ?? const PlayerTextConfig(),
          visibility: visibility ?? const PlayerVisibilityConfig(),
          playback: playback ?? const PlayerPlaybackConfig(),
        ),
      ),
    );
  }

  // Delegated getters to maintain clean property access and backwards compatibility
  String get videoSource => config.videoUrl;
  bool get isFile => config.isFile;
  bool get isLive => config.isLive;
  Uint8List? get videoBytes => config.videoBytes;
  List<VideoQuality>? get qualities => config.qualities;
  VideoQuality? get initialQuality => config.initialQuality;
  List<SubtitleTrack>? get subtitles => config.subtitles;
  SubtitleTrack? get initialSubtitle => config.initialSubtitle;
  List<VideoChapter>? get chapters => config.chapters;
  String? get viewerCount => config.viewerCount;
  PlayerStyleConfig get styling => config.styling;
  PlayerTextConfig get messages => config.messages;
  PlayerVisibilityConfig get visibility => config.visibility;
  PlayerPlaybackConfig get playback => config.playback;
  AdaptiveControlsBuilder? get controlsBuilder => config.controlsBuilder;
  SubtitleBuilder? get subtitleBuilder => config.subtitleBuilder;
  Widget Function(BuildContext context)? get loadingBuilder =>
      config.loadingBuilder;
  Widget Function(BuildContext context, String errorMessage)?
  get errorBuilder => config.errorBuilder;
  void Function(String event, Map<String, dynamic> data)?
  get onAnalyticsEvent => config.onAnalyticsEvent;
  VideoFileExtension? get extension => config.extension;
  VideoSourceType? get sourceType => config.sourceType;
  double? get aspectRatio => config.aspectRatio;
  String? get title => config.title;
  List<VideoEpisode>? get episodes => config.episodes;
  VideoEpisode? get currentEpisode => config.currentEpisode;
  void Function(VideoEpisode)? get onEpisodeSelected =>
      config.onEpisodeSelected;
  VoidCallback? get onNextEpisode => config.onNextEpisode;
  List<AudioTrack>? get audioTracks => config.audioTracks;
  AudioTrack? get currentAudioTrack => config.currentAudioTrack;
  void Function(AudioTrack)? get onAudioTrackSelected =>
      config.onAudioTrackSelected;
  bool get autoPipOnBackground => config.autoPipOnBackground;

  @override
  NormalVideoPlayerState createState() => NormalVideoPlayerState();
}

class NormalVideoPlayerState extends State<NormalVideoPlayer>
    with
        WidgetsBindingObserver,
        NormalPlayerLiveReconnectMixin,
        NormalPlayerControllerMixin,
        NormalPlayerSubtitlesMixin,
        NormalPlayerPlaybackResilienceMixin,
        NormalPlayerFullscreenMixin,
        NormalPlayerPipMixin {
  VideoEpisode? currentEpisode;
  AudioTrack? currentAudioTrack;
  String? currentTitle;
  final OverlayPortalController _fullscreenPortal = OverlayPortalController();
  PlayerSurfaceTier? _fullscreenTier;
  late final WatchSession _watch;

  @override
  bool get holdsPlayback => _watch.holding;

  /// Where a video opens without asking, if the app chose not to ask.
  Duration? get _jumpTo =>
      widget.config.askBeforeResume ? null : widget.config.startAt;

  final LiveDvrTracker _liveDvr = LiveDvrTracker();

  void _watchController() {
    final controller = videoPlayerController;
    if (controller == null) return;
    _watch.isLive = effectiveIsLive;
    _watch.watch(controller);
    final appleLive =
        effectiveIsLive &&
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.macOS);
    if (appleLive &&
        controller.value.isInitialized &&
        controller.value.duration < const Duration(seconds: 1)) {
      controller.value = controller.value.copyWith(duration: openLiveDuration);
    }
    liveControllers[controller] = effectiveIsLive;
    // Apple's player gives no window of its own, so the playlist is read.
    _liveDvr.follow(
      controller,
      source: effectiveSource,
      headers: widget.config.headers,
      position: () => controller.value.position,
      freshUrl: widget.config.freshUrl,
      enabled: appleLive,
    );
    widget.config.controller?.attach(controller, pause: () async => pause());
  }

  /// `hide()` asserts when called twice after the error view took the portal's
  /// place.
  void _hidePortal() {
    if (_fullscreenPortal.isShowing) _fullscreenPortal.hide();
  }

  @override
  VideoPlayerController? get resilienceController =>
      videoPlayerController ??
      NormalPlayerPipMixin.activeBackgroundMiniController;

  @override
  VideoPlayerController? get activePipController => videoPlayerController;

  @override
  void onHoldPlayback() => holdPlayback();

  @override
  void onResumeHeldPlayback() => resumeHeldPlayback();

  @override
  void onEnsurePlaybackContinues(bool wasPlaying) =>
      ensurePlaybackContinues(wasPlaying);

  @override
  bool onLeaveFullscreenForPip() {
    if (!isInFullscreen) return false;
    _hidePortal();
    fullscreenCoordinator.abandonFullscreenForPip();
    return true;
  }

  @override
  void initState() {
    super.initState();
    initPipListeners();
    initControllerState();
    _initStreamingState();
    _watch = WatchSession(widget.config);
    _watch.reloadVideo = (at) => openVideo(
      effectiveSource,
      quality: currentQuality,
      startAt: at,
      onPlaybackUpdate: _handlePlayerControllerUpdate,
      onEnsurePlayback: ensurePlaybackContinues,
    );
    initializeVideo(
      startAt: _jumpTo,
      onPlaybackUpdate: _handlePlayerControllerUpdate,
      onEnsurePlayback: ensurePlaybackContinues,
    );
    initSubtitles();
    initFullscreenCoordinator(
      onFullscreenChanged: () {
        ScreenProtectionService.setFullWindow(this, isInFullscreen);
        if (!isInFullscreen) _hidePortal();
      },
    );
    if (widget.config.preventScreenCapture) {
      ScreenProtectionService.setScreenshotAction(widget.config.onScreenshot);
      ScreenProtectionService.registerOwner(this);
    }
  }

  void _initStreamingState() {
    currentEpisode = widget.currentEpisode ?? widget.episodes?.firstOrNull;
    currentAudioTrack =
        widget.currentAudioTrack ?? widget.audioTracks?.firstOrNull;
    currentTitle = _computeEffectiveTitle();
  }

  String? _computeEffectiveTitle() {
    if (currentEpisode != null) {
      final baseTitle = widget.title;
      if (baseTitle != null && baseTitle.isNotEmpty) {
        if (baseTitle.contains(currentEpisode!.title)) {
          return baseTitle;
        }
        return '$baseTitle - ${currentEpisode!.title}';
      }
      return currentEpisode!.title;
    }
    return widget.title;
  }

  void _handleEpisodeSelected(VideoEpisode episode) {
    setState(() {
      currentEpisode = episode;
      currentTitle = _computeEffectiveTitle();
    });

    if (episode.videoUrl != null &&
        episode.videoUrl!.isNotEmpty &&
        episode.videoUrl != effectiveSource) {
      _watch.reset();
      openVideo(
        episode.videoUrl!,
        quality: currentQuality == null
            ? null
            : VideoQuality(
                title: currentQuality!.title,
                url: episode.videoUrl!,
              ),
        onPlaybackUpdate: _handlePlayerControllerUpdate,
        onEnsurePlayback: ensurePlaybackContinues,
      );
    } else {
      seekTo(Duration.zero);
      play();
    }

    widget.onEpisodeSelected?.call(episode);
  }

  void _handleNextEpisode() {
    final value = videoPlayerController?.value;
    playNextOpened =
        value != null &&
        value.duration > Duration.zero &&
        value.position >= value.duration;
    widget.onNextEpisode?.call();

    final next = nextEpisodeAfter(widget.episodes, currentEpisode);
    if (next != null) _handleEpisodeSelected(next);
  }

  /// Whether "next" has anywhere to go, in the list or in the app.
  bool get _hasNext =>
      widget.onNextEpisode != null ||
      nextEpisodeAfter(widget.episodes, currentEpisode) != null;

  void _handleAudioTrackSelected(AudioTrack track) {
    setState(() {
      currentAudioTrack = track;
    });
    widget.onAudioTrackSelected?.call(track);
  }

  void _syncStreamingStateOnUpdate(NormalVideoPlayer oldWidget) {
    if (widget.currentEpisode != oldWidget.currentEpisode &&
        widget.currentEpisode != null) {
      currentEpisode = widget.currentEpisode;
    }
    if (widget.currentAudioTrack != oldWidget.currentAudioTrack &&
        widget.currentAudioTrack != null) {
      currentAudioTrack = widget.currentAudioTrack;
    }
    if (widget.title != oldWidget.title ||
        widget.currentEpisode != oldWidget.currentEpisode) {
      currentTitle = _computeEffectiveTitle();
    }
  }

  @override
  void didUpdateWidget(covariant NormalVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newVideo =
        oldWidget.videoSource != widget.videoSource ||
        !identical(oldWidget.videoBytes, widget.videoBytes);
    if (!newVideo) syncQualityOnUpdate(oldWidget);
    syncSubtitlesOnUpdate(oldWidget);
    _syncStreamingStateOnUpdate(oldWidget);
    _watch.config = widget.config;
    if (oldWidget.config.controller != widget.config.controller) {
      oldWidget.config.controller?.detach();
    }
    if (newVideo) {
      _openNewVideo();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _watch.configChanged();
      });
    }
    if (oldWidget.config.preventScreenCapture !=
            widget.config.preventScreenCapture ||
        oldWidget.config.onScreenshot != widget.config.onScreenshot) {
      ScreenProtectionService.setScreenshotAction(
        widget.config.preventScreenCapture ? widget.config.onScreenshot : null,
      );
      ScreenProtectionService.setEnabledFor(
        this,
        widget.config.preventScreenCapture,
      );
    }

    if (oldWidget.config.autoPipOnBackground !=
        widget.config.autoPipOnBackground) {
      NativePipService.setPipEnabled(
        widget.config.autoPipOnBackground,
        url: activePipController?.dataSource,
      );
      syncWebAutoPip(widget.config.autoPipOnBackground);
    }

    if (isInFullscreen || isInMiniPlayer) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        rebuildFullscreenOverlayIfNeeded();
        if (isInMiniPlayer) {
          miniPlayerOverlayEntry?.markNeedsBuild();
        }
      });
    }
  }

  void _openNewVideo() {
    final quality = qualityForNewVideo();
    final url = hasInMemoryData
        ? 'data:video/mp4;base64,${base64Encode(widget.videoBytes!)}'
        : quality?.url ?? widget.videoSource;
    // The player already moved there itself, as when "next" was pressed.
    if (url == effectiveSource || widget.videoSource == effectiveSource) {
      return;
    }
    _watch.reset(startAt: widget.config.startAt);
    openVideo(
      url,
      quality: quality,
      startAt: _jumpTo,
      onPlaybackUpdate: _handlePlayerControllerUpdate,
      onEnsurePlayback: ensurePlaybackContinues,
    );
  }

  bool _wasPlaying = false;

  /// A mini player left over from another page stops when this video starts, so
  /// two videos are never heard at once.
  void _pauseLeftoverMiniPlayer() {
    final playing = videoPlayerController?.value.isPlaying ?? false;
    if (playing && !_wasPlaying) {
      final other = NormalPlayerPipMixin.activeBackgroundMiniController;
      if (other != null &&
          other != videoPlayerController &&
          other.value.isPlaying) {
        other.pause();
      }
    }
    _wasPlaying = playing;
  }

  void _handlePlayerControllerUpdate() {
    _watchController();
    _pauseLeftoverMiniPlayer();
    handleControllerPlaybackUpdate(
      handlePipControllerUpdate,
      listener: _handlePlayerControllerUpdate,
    );
  }

  @override
  void setState(VoidCallback fn) {
    super.setState(fn);
    rebuildFullscreenOverlayIfNeeded();
  }

  @override
  void liveReconnected() {
    super.liveReconnected();
    // The mini player must move to the new controller too.
    if (isInMiniPlayer) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) miniPlayerOverlayEntry?.markNeedsBuild();
      });
    }
  }

  @override
  void dispose() {
    _liveDvr.stop();
    widget.config.controller?.detach();
    ScreenProtectionService.setScreenshotAction(null);
    ScreenProtectionService.unregisterOwner(this);
    ScreenProtectionService.setFullWindow(this, false);
    disposeFullscreenCoordinator();
    handlePipDisposal(() {
      videoPlayerController?.removeListener(_handlePlayerControllerUpdate);
      videoPlayerController?.dispose();
      _watch.dispose();
    }, onBackgroundClosed: _watch.dispose);
    super.dispose();
  }

  @override
  PlayerTextConfig resolveEffectiveMessages(BuildContext context) =>
      widget.messages.resolveFor(context);

  void _handleOpenFullscreen() {
    final window = MediaQuery.maybeSizeOf(context) ?? Size.zero;
    final player = context.size ?? window;
    _fullscreenTier =
        PlayerSurfaceScope.maybeOf(context) ??
        resolvePlayerSurfaceTier(window: window, player: player);
    _fullscreenPortal.show();
    enterSystemFullscreenView(
      onBeforeOpen: holdPlayback,
      onAfterOpen: () {
        resumeHeldPlayback();
        final ctrl = videoPlayerController;
        final held = heldPosition;
        if (ctrl != null &&
            ctrl.value.isInitialized &&
            held != null &&
            held > Duration.zero) {
          ctrl.seekTo(held);
        }
      },
    );
  }

  void _handleCloseFullscreen() {
    _hidePortal();
    closeFullscreenView(
      onBeforeClose: holdPlayback,
      onAfterClose: resumeHeldPlayback,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (hasError) {
      // The error replaces the fullscreen surface, so leave fullscreen too or
      // the phone stays sideways with its bars hidden.
      if (isInFullscreen) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && hasError && isInFullscreen) _handleCloseFullscreen();
        });
      }
      return NormalPlayerErrorWidget(
        retryText: resolveEffectiveMessages(context).retryText,
        errorMessage: errorMessage,
        styling: widget.styling,
        customBuilder: widget.errorBuilder,
        onRetry: () {
          setState(() {
            hasError = false;
            isInitialized = false;
          });
          initializeVideo(
            startAt: positionAtError,
            wasPlaying: positionAtError != null,
            onPlaybackUpdate: _handlePlayerControllerUpdate,
            onEnsurePlayback: ensurePlaybackContinues,
          );
        },
      );
    }

    if (!isInitialized) {
      final loading = NormalPlayerLoadingWidget(
        styling: widget.styling,
        customBuilder: widget.loadingBuilder,
        controller: videoPlayerController,
      );
      final poster = widget.config.poster;
      if (poster == null) return loading;
      return DecoratedBox(
        decoration: BoxDecoration(
          image: DecorationImage(image: poster, fit: BoxFit.cover),
        ),
        child: loading,
      );
    }

    final effectiveMessages = resolveEffectiveMessages(context);
    final inNativePip = NativePipService.isInPip.value;
    final showControls = !inNativePip && widget.visibility.showControls;

    _watchController();
    final view = NormalPlayerView(
      controller: videoPlayerController!,
      showControls: showControls,
      isFullScreen: isInFullscreen,
      isLive: effectiveIsLive,
      controlsBuilder: widget.controlsBuilder,
      subtitleBuilder: widget.subtitleBuilder,
      styling: widget.styling,
      messages: effectiveMessages,
      visibility: widget.visibility,
      playback: widget.playback,
      onAnalyticsEvent: widget.onAnalyticsEvent,
      qualities: widget.qualities,
      currentQuality: currentQuality,
      onQualitySelected: (q) {
        if (q != currentQuality) {
          widget.onAnalyticsEvent?.call(PlayerEvents.qualityChanged, {
            PlayerEvents.paramQuality: q.title,
          });
        }
        changeQuality(
          q,
          onPlaybackUpdate: _handlePlayerControllerUpdate,
          onEnsurePlayback: ensurePlaybackContinues,
        );
      },
      subtitles: widget.subtitles,
      currentSubtitleTrack: currentSubtitleTrack,
      onSubtitleSelected: (track) {
        if (track != currentSubtitleTrack) {
          widget.onAnalyticsEvent?.call(PlayerEvents.subtitleChanged, {
            PlayerEvents.paramSubtitle: track?.title ?? 'off',
          });
        }
        changeSubtitleTrack(track);
      },
      parsedSubtitles: parsedSubtitles,
      chapters: widget.chapters,
      viewerCount: widget.viewerCount,
      onEnterFullscreen: _handleOpenFullscreen,
      onExitFullscreen: _handleCloseFullscreen,
      onMiniPlayerPressed: openMiniPlayer,
      title: currentTitle,
      episodes: widget.episodes,
      currentEpisode: currentEpisode,
      onEpisodeSelected: _handleEpisodeSelected,
      onNextEpisode: _hasNext ? _handleNextEpisode : null,
      audioTracks: widget.audioTracks,
      currentAudioTrack: currentAudioTrack,
      onAudioTrackSelected: _handleAudioTrackSelected,
    );
    // The picture stays under the loader, so the controls keep working.
    final playerView = WatchScope(
      session: _watch,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          view,
          if (reconnecting)
            Positioned.fill(
              child: IgnorePointer(
                child: NormalPlayerReconnectingLoader(
                  styling: widget.styling,
                  customBuilder: widget.loadingBuilder,
                ),
              ),
            ),
        ],
      ),
    );

    final resolvedAspectRatio =
        widget.aspectRatio ??
        ((videoPlayerController!.value.isInitialized &&
                videoPlayerController!.value.aspectRatio > 0 &&
                !videoPlayerController!.value.size.isEmpty &&
                videoPlayerController!.value.size.width > 0 &&
                videoPlayerController!.value.size.height > 0)
            ? videoPlayerController!.value.aspectRatio
            : 16 / 9);

    final displayMode = inNativePip
        ? NormalPlayerDisplayMode.nativePip
        : isInFullscreen
        ? NormalPlayerDisplayMode.fullscreen
        : isInMiniPlayer
        ? NormalPlayerDisplayMode.miniPlayer
        : NormalPlayerDisplayMode.normal;

    final Widget contentChild = switch (displayMode) {
      NormalPlayerDisplayMode.fullscreen => const SizedBox.shrink(),
      NormalPlayerDisplayMode.miniPlayer => NormalMiniPlayerPlaceholder(
        restoreText: effectiveMessages.restorePlayerText,
        onRestore: () => closeMiniPlayer(pauseOnClose: false),
      ),
      NormalPlayerDisplayMode.nativePip => NormalNativePipView(
        controller: videoPlayerController!,
        playerView: playerView,
        messages: effectiveMessages,
        onClose: () {
          videoPlayerController?.pause();
          NativePipService.closePip();
        },
        onExpand: NativePipService.exitPip,
        onPlayPause: () {
          final ctrl = videoPlayerController;
          if (ctrl == null) return;
          if (ctrl.value.isPlaying) {
            ctrl.pause();
          } else {
            ctrl.play();
          }
          lastReportedPipPlaying = !ctrl.value.isPlaying;
          NativePipService.updatePlaybackState(
            isPlaying: !ctrl.value.isPlaying,
            url: ctrl.dataSource,
            positionMs: ctrl.value.position.inMilliseconds,
          );
        },
        onSeekBackward: () => pipSeek(-10),
        onSeekForward: () => pipSeek(10),
        mirrorTimeline: widget.playback.mirrorProgressBarInRtl,
      ),
      NormalPlayerDisplayMode.normal => playerView,
    };

    return OverlayPortal(
      controller: _fullscreenPortal,
      overlayLocation: OverlayChildLocation.rootOverlay,
      overlayChildBuilder: (overlayContext) {
        if (!isInFullscreen) return const SizedBox.shrink();
        return MediaQuery.removePadding(
          context: overlayContext,
          removeTop: true,
          removeBottom: true,
          removeLeft: true,
          removeRight: true,
          child: SizedBox.expand(
            child: PlayerSurfaceScope(
              tier: _fullscreenTier ?? PlayerSurfaceTier.desktop,
              child: NormalFullscreenOverlay(
                textDirection: effectiveMessages.resolveTextDirection(
                  overlayContext,
                ),
                onExitFullscreen: _handleCloseFullscreen,
                child: playerView,
              ),
            ),
          ),
        );
      },
      child: ValueListenableBuilder<VoidCallback?>(
        valueListenable: openMenuOf(videoPlayerController!),
        builder: (context, closeMenu, child) => PopScope(
          // Back closes an open menu first, then fullscreen, then the page.
          canPop: !isInFullscreen && closeMenu == null,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            if (closeMenu != null) {
              closeMenu();
            } else if (isInFullscreen) {
              _handleCloseFullscreen();
            }
          },
          child: child!,
        ),
        child: ClipRRect(
          borderRadius: inNativePip
              ? BorderRadius.zero
              : BorderRadius.circular(8),
          child: Directionality(
            textDirection: effectiveMessages.resolveTextDirection(context),
            child: AspectRatio(
              aspectRatio: resolvedAspectRatio,
              child: contentChild,
            ),
          ),
        ),
      ),
    );
  }

  // Public playback API
  void play() {
    playAfterReconnect = true;
    videoPlayerController?.play();
  }

  void pause() {
    playAfterReconnect = false;
    cancelPlaybackResilience();
    videoPlayerController?.pause();
  }

  void seekTo(Duration position) => videoPlayerController?.seekTo(position);
  Duration get currentPosition =>
      videoPlayerController?.value.position ?? Duration.zero;
  Duration get duration =>
      videoPlayerController?.value.duration ?? Duration.zero;
  bool get isPlaying => videoPlayerController?.value.isPlaying ?? false;
  void setPlaybackSpeed(double speed) =>
      videoPlayerController?.setPlaybackSpeed(speed);
}
