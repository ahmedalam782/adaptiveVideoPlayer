import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:material_ui/material_ui.dart';

import '../../core/services/native_pip_service.dart';
import '../../youtube_player/models/player_text_config.dart';
import '../normal_video_player.dart';
import '../utils/fullscreen_utils_export.dart';
import '../utils/player_chrome_utils.dart';
import '../utils/video_player_web_safe.dart';
import '../widgets/normal_mini_player_overlay.dart';

/// Mixin handling Picture-in-Picture (OS native and in-app floating mini-player) for [NormalVideoPlayer].
mixin NormalPlayerPipMixin on State<NormalVideoPlayer>, WidgetsBindingObserver {
  static OverlayEntry? activeBackgroundMiniEntry;
  static VideoPlayerController? activeBackgroundMiniController;

  static void disposeBackgroundMiniPlayer() {
    exitDesktopPipMode();
    activeBackgroundMiniEntry?.remove();
    activeBackgroundMiniEntry = null;
    _onBackgroundMiniClosed?.call();
    _onBackgroundMiniClosed = null;
    activeBackgroundMiniController?.dispose();
    activeBackgroundMiniController = null;
  }

  /// Releases what the page's player kept running for its mini player.
  static VoidCallback? _onBackgroundMiniClosed;

  OverlayEntry? miniPlayerOverlayEntry;
  bool transferredToBackgroundMini = false;
  bool? lastReportedPipPlaying;
  bool _pausedFlutterForIosPip = false;

  bool get isInMiniPlayer => miniPlayerOverlayEntry != null;

  VideoPlayerController? get activePipController;
  PlayerTextConfig resolveEffectiveMessages(BuildContext context);
  void onHoldPlayback();
  void onResumeHeldPlayback();
  void onEnsurePlaybackContinues(bool wasPlaying);
  bool onLeaveFullscreenForPip();

  void initPipListeners() {
    WidgetsBinding.instance.addObserver(this);
    NativePipService.isInPip.addListener(_onNativePipModeChanged);
    NativePipService.pipAction.addListener(_onPipActionReceived);
    NativePipService.restoredPositionMs.addListener(_onPipPositionRestored);
    NativePipService.pipSessionEnd.addListener(_onPipSessionEnded);
    NativePipService.setPipEnabled(
      widget.config.autoPipOnBackground,
      url: activePipController?.dataSource,
    );
    if (kIsWeb) {
      enableWebAutoPictureInPicture(widget.config.autoPipOnBackground);
    }
  }

  void syncWebAutoPip(bool enabled) {
    if (kIsWeb) {
      enableWebAutoPictureInPicture(enabled);
    }
  }

  void disposePipListeners() {
    WidgetsBinding.instance.removeObserver(this);
    NativePipService.isInPip.removeListener(_onNativePipModeChanged);
    NativePipService.pipAction.removeListener(_onPipActionReceived);
    NativePipService.restoredPositionMs.removeListener(_onPipPositionRestored);
    NativePipService.pipSessionEnd.removeListener(_onPipSessionEnded);
    syncWebAutoPip(false);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!widget.config.autoPipOnBackground) return;
    // Auto-PiP on app backgrounding / minimize is enabled for Android, iOS, Windows, and macOS.
    // Web does not support native OS window manipulation.
    if (kIsWeb) return;

    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      final ctrl = activePipController;
      if (ctrl != null && ctrl.value.isInitialized && ctrl.value.isPlaying) {
        if (!kIsWeb && (defaultTargetPlatform == TargetPlatform.iOS)) {
          NativePipService.updatePlaybackState(
            isPlaying: true,
            url: ctrl.dataSource,
            positionMs: ctrl.value.position.inMilliseconds,
          );
        }
        if (!NativePipService.isInPip.value && !isInMiniPlayer) {
          if (state == AppLifecycleState.paused ||
              state == AppLifecycleState.hidden) {
            openMiniPlayer();
          }
        }
      }
    }
  }

  void _onPipPositionRestored() {
    final posMs = NativePipService.restoredPositionMs.value;
    if (posMs != null && activePipController != null) {
      activePipController!.seekTo(Duration(milliseconds: posMs));
    }
  }

  Future<void> _onPipSessionEnded() async {
    final end = NativePipService.pipSessionEnd.value;
    final ctrl = activePipController;
    if (end == null || ctrl == null) return;
    if (end.positionMs >= 0) {
      await ctrl.seekTo(Duration(milliseconds: end.positionMs));
    }
    if (!mounted && activePipController == null) return;
    // Closing the PiP window stops playback. Returning to the app continues
    // only when the video was still playing inside PiP.
    final continuePlaying = !end.dismissed && end.isPlaying;
    if (continuePlaying) {
      await ctrl.play();
    } else {
      await ctrl.pause();
    }
    lastReportedPipPlaying = continuePlaying;
    _pausedFlutterForIosPip = false;
    if (mounted) setState(() {});
  }

  void _onNativePipModeChanged() {
    onHoldPlayback();
    final ctrl = activePipController;
    final inPip = NativePipService.isInPip.value;
    // iOS PiP plays a separate AVPlayer. Pause the in-app player so closing
    // the PiP window cannot leave that player running.
    if (inPip &&
        ctrl != null &&
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.iOS) &&
        ctrl.value.isPlaying) {
      _pausedFlutterForIosPip = true;
      ctrl.pause();
    }
    if (mounted) {
      setState(() {});
      if (inPip &&
          ctrl != null &&
          (kIsWeb || !(defaultTargetPlatform == TargetPlatform.iOS))) {
        final currentPlaying = ctrl.value.isPlaying;
        lastReportedPipPlaying = currentPlaying;
        NativePipService.updatePlaybackState(
          isPlaying: currentPlaying,
          url: ctrl.dataSource,
          positionMs: ctrl.value.position.inMilliseconds,
        );
      }
    }
    onResumeHeldPlayback();
  }

  void _onPipActionReceived() {
    if (!mounted) return;
    final action = NativePipService.pipAction.value;
    if (action == 'toggle_play') {
      final ctrl = activePipController;
      if (ctrl != null) {
        final isPlaying = ctrl.value.isPlaying;
        if (isPlaying) {
          ctrl.pause();
        } else {
          ctrl.play();
        }
        lastReportedPipPlaying = !isPlaying;
        NativePipService.updatePlaybackState(
          isPlaying: !isPlaying,
          url: ctrl.dataSource,
          positionMs: ctrl.value.position.inMilliseconds,
        );
        if (mounted) setState(() {});
      }
    } else if (action == 'seek_backward') {
      final ctrl = activePipController;
      if (ctrl != null) {
        final target = ctrl.value.position - const Duration(seconds: 10);
        ctrl.seekTo(target < Duration.zero ? Duration.zero : target);
      }
    } else if (action == 'seek_forward') {
      final ctrl = activePipController;
      if (ctrl != null) {
        final target = ctrl.value.position + const Duration(seconds: 10);
        final dur = ctrl.value.duration;
        ctrl.seekTo(target > dur ? dur : target);
      }
    }
  }

  void handlePipControllerUpdate() {
    if (_pausedFlutterForIosPip) {
      if (activePipController?.value.isPlaying == false) {
        _pausedFlutterForIosPip = false;
      }
      return;
    }
    final ctrl = activePipController;
    if (ctrl != null && ctrl.value.isInitialized) {
      final currentPlaying = ctrl.value.isPlaying;
      if (lastReportedPipPlaying != currentPlaying) {
        lastReportedPipPlaying = currentPlaying;
        NativePipService.updatePlaybackState(
          isPlaying: currentPlaying,
          url: ctrl.dataSource,
          positionMs: ctrl.value.position.inMilliseconds,
        );
      }
    }
  }

  void pipSeek(int seconds) {
    final ctrl = activePipController;
    if (ctrl == null || !ctrl.value.isInitialized) return;
    var target = ctrl.value.position + Duration(seconds: seconds);
    if (target.isNegative) target = Duration.zero;
    final duration = ctrl.value.duration;
    if (duration > Duration.zero && target > duration) target = duration;
    ctrl.seekTo(target);
  }

  void openMiniPlayer() async {
    if (onLeaveFullscreenForPip()) {
      if (!kIsWeb && (defaultTargetPlatform == TargetPlatform.macOS)) {
        markDesktopFullscreenExited();
        NativePipService.isInPip.value = true;
      }
      // Let the fullscreen surface leave the tree before the window shrinks.
      await WidgetsBinding.instance.endOfFrame;
    }
    if (!mounted) return;
    if (!kIsWeb &&
        ((defaultTargetPlatform == TargetPlatform.android) ||
            (defaultTargetPlatform == TargetPlatform.iOS) ||
            (defaultTargetPlatform == TargetPlatform.windows) ||
            (defaultTargetPlatform == TargetPlatform.macOS))) {
      final ctrl = activePipController;
      final entered = await NativePipService.enterPip(
        url: ctrl?.dataSource,
        positionMs: ctrl?.value.position.inMilliseconds,
        isPlaying: ctrl?.value.isPlaying,
      );
      if (entered) return;
    }
    if (!mounted) return;
    final ctrl = activePipController;
    if (isInMiniPlayer || ctrl == null) return;
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    // Clean up any older background mini-player before opening a new one
    disposeBackgroundMiniPlayer();

    final wasPlaying = ctrl.value.isPlaying;
    final initialMessages = resolveEffectiveMessages(context);
    final initialStyling = widget.styling;
    // Read now: the entry can outlive the page.
    final mirrorTimeline = widget.playback.mirrorProgressBarInRtl;

    // Read now: the mini player can outlive the page.
    final watermark = widget.config.watermark;
    final episodeTitle = widget.currentEpisode?.title;
    final courseTitle = widget.title;
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (overlayCtx) {
        final effectiveMessages = mounted
            ? resolveEffectiveMessages(context)
            : initialMessages;
        final styling = mounted ? widget.styling : initialStyling;
        final activeCtrl =
            activePipController ?? activeBackgroundMiniController ?? ctrl;
        return NormalMiniPlayerOverlay(
          controller: activeCtrl,
          watermark: watermark,
          title: PlayerChromeUtils.headline(
            title: courseTitle,
            episodeTitle: episodeTitle,
          ),
          subtitle:
              (episodeTitle != null &&
                  episodeTitle.isNotEmpty &&
                  courseTitle != null &&
                  courseTitle != episodeTitle)
              ? courseTitle
              : null,
          messages: effectiveMessages,
          styling: styling,
          mirrorTimeline: mirrorTimeline,
          // With the page gone there is nothing to expand into, except when
          // the whole window is the mini player.
          onExpand: mounted
              ? () => closeMiniPlayer(pauseOnClose: false)
              : isDesktopPipMode()
              ? disposeBackgroundMiniPlayer
              : null,
          onClose: () {
            if (mounted) {
              closeMiniPlayer(pauseOnClose: true);
            } else {
              disposeBackgroundMiniPlayer();
            }
          },
        );
      },
    );
    miniPlayerOverlayEntry = entry;
    overlay.insert(entry);
    if (mounted) setState(() {});

    // The browser also gets its own PiP window. Windows and macOS were already
    // asked above; asking again would show two copies of the same video.
    if (kIsWeb) enterDesktopPipMode();
    entry.markNeedsBuild();

    if (wasPlaying) {
      onEnsurePlaybackContinues(true);
    } else {
      // Refresh current position frame for mobile texture attachment
      ctrl.seekTo(ctrl.value.position);
    }
    widget.onAnalyticsEvent?.call('mini_player_opened', {});
  }

  void closeMiniPlayer({bool pauseOnClose = false}) {
    if (!isInMiniPlayer) return;
    final wasPlaying = activePipController?.value.isPlaying ?? false;
    exitDesktopPipMode();
    miniPlayerOverlayEntry?.remove();
    miniPlayerOverlayEntry = null;
    if (pauseOnClose) {
      activePipController?.pause();
    } else {
      onEnsurePlaybackContinues(wasPlaying);
    }
    if (mounted) setState(() {});
    widget.onAnalyticsEvent?.call('mini_player_closed', {
      'paused': pauseOnClose,
    });
  }

  /// [onBackgroundClosed] runs when a mini player that outlived its page
  /// closes, which is when [onStandardDispose] is skipped.
  void handlePipDisposal(
    VoidCallback onStandardDispose, {
    VoidCallback? onBackgroundClosed,
  }) {
    disposePipListeners();
    if (isInMiniPlayer && activePipController != null) {
      // Keep mini-player and controller alive in background when page pops
      activeBackgroundMiniEntry = miniPlayerOverlayEntry;
      activeBackgroundMiniController = activePipController;
      _onBackgroundMiniClosed = onBackgroundClosed;
      miniPlayerOverlayEntry = null;
      transferredToBackgroundMini = true;
      // Rebuilt without the buttons that needed this page.
      final entry = activeBackgroundMiniEntry!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (activeBackgroundMiniEntry == entry) entry.markNeedsBuild();
      });
    } else if (!transferredToBackgroundMini) {
      miniPlayerOverlayEntry?.remove();
      miniPlayerOverlayEntry = null;
      onStandardDispose();
    }
  }
}
