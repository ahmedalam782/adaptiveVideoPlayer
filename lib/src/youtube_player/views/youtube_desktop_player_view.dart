import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/services/native_pip_service.dart';
import '../../core/utils/player_rules.dart';
import '../models/youtube_player_config.dart';
import '../widgets/youtube_desktop_overlay.dart';
import '../widgets/youtube_desktop_pip_placeholder.dart';
import '../widgets/youtube_webview_player_export.dart';
import 'youtube_desktop_player_with_overlay.dart';

/// Type alias recognizing [YouTubeDesktopPlayerView] as the unified native player for all non-web platforms (Android, iOS, Windows, macOS, Linux).
typedef YouTubeNativePlayerView = YouTubeDesktopPlayerView;

/// Renders the desktop/mobile native YouTube player view with webview, gestures/keyboard shortcuts, and animated seek overlay (+10, +20, +30).
class YouTubeDesktopPlayerView extends StatefulWidget {
  final GlobalKey<YouTubeWebViewPlayerState> desktopWebViewKey;
  final String videoId;
  final YouTubePlayerConfig config;
  final YouTubeDesktopFullscreenManager fullscreenManager;
  final double? aspectRatio;
  final VoidCallback onReady;
  final VoidCallback? onEnded;
  final ValueChanged<int>? onPlayerStateChanged;
  final bool isLive;
  final String? viewerCount;
  final YouTubeLiveBadgeBuilder? liveBadgeBuilder;

  const YouTubeDesktopPlayerView({
    super.key,
    required this.desktopWebViewKey,
    required this.videoId,
    required this.config,
    required this.fullscreenManager,
    this.aspectRatio,
    required this.onReady,
    this.onEnded,
    this.onPlayerStateChanged,
    this.isLive = false,
    this.viewerCount,
    this.liveBadgeBuilder,
  });

  @override
  State<YouTubeDesktopPlayerView> createState() =>
      _YouTubeDesktopPlayerViewState();
}

class _YouTubeDesktopPlayerViewState extends State<YouTubeDesktopPlayerView>
    with WidgetsBindingObserver {
  int _seekDirection = 0;
  int _seekSeconds = 10;
  Timer? _seekResetTimer;
  Timer? _controlsHideTimer;
  bool _isHovered = true;
  bool _isPlaying = false;
  int _positionSeconds = 0;
  int _durationSeconds = 0;

  bool get _usesWebViewPip =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.iOS);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    NativePipService.isInPip.addListener(_onNativePipModeChanged);
    NativePipService.pipAction.addListener(_onPipActionReceived);
    if (!kIsWeb && (defaultTargetPlatform == TargetPlatform.android)) {
      NativePipService.setPipEnabled(true);
    } else if (_usesWebViewPip) {
      // The hidden AVPlayer would start a second video and reload it.
      NativePipService.setPipEnabled(false);
      NativePipService.closePip();
    }
    // The player shown inside the full screen page starts with the button on.
    if (widget.fullscreenManager.isInFullscreen) _syncAfterLoad();
  }

  bool _lastFullscreen = false;

  void _syncAfterLoad() {
    for (final ms in const [300, 1200, 3000]) {
      Future.delayed(Duration(milliseconds: ms), () {
        if (mounted) _syncMiniPlayerButtonForPip();
      });
    }
  }

  AppLifecycleState _lastLifecycle = AppLifecycleState.resumed;

  // resumed, inactive, hidden, paused: the app is leaving when this grows and
  // coming back when it shrinks.
  static const _lifecycleDepth = {
    AppLifecycleState.resumed: 0,
    AppLifecycleState.inactive: 1,
    AppLifecycleState.hidden: 2,
    AppLifecycleState.paused: 3,
    AppLifecycleState.detached: 4,
  };

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final leaving = _lifecycleDepth[state]! > _lifecycleDepth[_lastLifecycle]!;
    _lastLifecycle = state;
    if (state == AppLifecycleState.resumed) return;
    if (!kIsWeb &&
        youTubeStartsPipOnLifecycle(state, defaultTargetPlatform) &&
        leaving &&
        _isPlaying) {
      // Asked again on each step of leaving the app: iOS often refuses the
      // first ask while the app is still on its way out. The page ignores the
      // ask when the video is already in picture in picture.
      widget.desktopWebViewKey.currentState?.enterPictureInPicture();
    }
  }

  void _onPipActionReceived() {
    if (!mounted) return;
    final action = NativePipService.pipAction.value;
    if (action == 'toggle_play') {
      _togglePlayPause();
    } else if (action == 'seek_backward') {
      _seekBy(-10);
    } else if (action == 'seek_forward') {
      _seekBy(10);
    }
  }

  void _onNativePipModeChanged() {
    if (!mounted) return;
    if (NativePipService.isInPip.value && widget.fullscreenManager.isInPip) {
      widget.fullscreenManager.closePip(pauseOnClose: false);
    }
    _syncMiniPlayerButtonForPip();
    Future.delayed(const Duration(milliseconds: 150), () {
      if (mounted) _syncMiniPlayerButtonForPip();
    });
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _syncMiniPlayerButtonForPip();
    });
    setState(() {});
  }

  void _syncMiniPlayerButtonForPip() {
    final inPip =
        widget.fullscreenManager.isInPip || NativePipService.isInPip.value;
    // Full screen has its own bar, and the button would sit on the video.
    final show =
        !inPip &&
        !widget.fullscreenManager.isInFullscreen &&
        widget.config.visibility.showControls &&
        widget.config.visibility.showYouTubePipButton;
    widget.desktopWebViewKey.currentState?.setMiniPlayerButtonVisible(show);
  }

  @override
  void didUpdateWidget(covariant YouTubeDesktopPlayerView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final fullscreenNow = widget.fullscreenManager.isInFullscreen;
    if (fullscreenNow != _lastFullscreen) {
      _lastFullscreen = fullscreenNow;
      _syncMiniPlayerButtonForPip();
      _syncAfterLoad();
    }
    if (oldWidget.fullscreenManager.isInPip !=
        widget.fullscreenManager.isInPip) {
      _syncMiniPlayerButtonForPip();
    }
    if (oldWidget.fullscreenManager.isInPip &&
        !widget.fullscreenManager.isInPip) {
      _isHovered = true;
      _scheduleHideControls();
    } else if (oldWidget.fullscreenManager.isInFullscreen &&
        !widget.fullscreenManager.isInFullscreen) {
      _isHovered = true;
      _scheduleHideControls();
    }
  }

  void _onControlsVisibilityChanged(bool visible) {
    if (!mounted) return;
    _controlsHideTimer?.cancel();
    if (_isHovered != visible) {
      setState(() {
        _isHovered = visible;
      });
    }
    if (visible) {
      _scheduleHideControls();
    }
  }

  void _onMouseActivity() {
    if (!mounted) return;
    if (!_isHovered) {
      setState(() {
        _isHovered = true;
      });
    }
    _scheduleHideControls();
  }

  void _scheduleHideControls() {
    _controlsHideTimer?.cancel();
    if (_isPlaying) {
      _controlsHideTimer = Timer(const Duration(milliseconds: 2600), () {
        if (mounted && _isPlaying) {
          setState(() {
            _isHovered = false;
          });
        }
      });
    }
  }

  void _triggerSeekFeedback(int direction) {
    if (!mounted) return;
    _seekResetTimer?.cancel();
    setState(() {
      if (_seekDirection == direction) {
        _seekSeconds += 10;
      } else {
        _seekDirection = direction;
        _seekSeconds = 10;
      }
    });
    _seekResetTimer = Timer(const Duration(milliseconds: 900), () {
      if (mounted) {
        setState(() {
          _seekDirection = 0;
          _seekSeconds = 10;
        });
      }
    });
  }

  double get _pipProgress {
    if (_durationSeconds <= 0) return 0;
    return (_positionSeconds / _durationSeconds).clamp(0.0, 1.0);
  }

  void _rememberPlayback(int positionSeconds, int durationSeconds) {
    final duration = durationSeconds > 0 ? durationSeconds : _durationSeconds;
    final changed =
        positionSeconds != _positionSeconds || duration != _durationSeconds;
    _positionSeconds = positionSeconds;
    if (duration > 0) _durationSeconds = duration;
    if (changed && mounted) setState(() {});
  }

  void _seekBy(int offsetSeconds) async {
    final state = widget.desktopWebViewKey.currentState;
    if (state != null) {
      final cur = await state.getCurrentTime() ?? state.currentPosition;
      final target = (cur + offsetSeconds).clamp(0, 999999);
      state.seekTo(target);
      _triggerSeekFeedback(offsetSeconds > 0 ? 1 : -1);
    }
  }

  void _togglePlayPause() async {
    final state = widget.desktopWebViewKey.currentState;
    if (state != null) {
      if (_isPlaying) {
        state.pause();
      } else {
        state.play();
        if (!widget.config.playback.mute) {
          state.unMute();
        }
      }
    }
  }

  void _toggleMute() {
    final state = widget.desktopWebViewKey.currentState;
    state?.mute();
  }

  void _toggleFullscreen() {
    if (widget.fullscreenManager.isInFullscreen) {
      widget.fullscreenManager.closeFullscreen();
    } else {
      _openFullscreen();
    }
  }

  void _openFullscreen() {
    widget.fullscreenManager.openFullscreen(
      desktopPlayerBuilder: _buildPlayerWithOverlay,
      textDirection: widget.config.text.resolveTextDirection(context),
    );
  }

  void _togglePip() {
    if (widget.fullscreenManager.isInPip) {
      widget.fullscreenManager.closePip(pauseOnClose: false);
    } else {
      _openPip();
    }
  }

  void _openPip() async {
    if (widget.fullscreenManager.isInFullscreen) {
      widget.fullscreenManager.closeFullscreen();
    }
    if (_usesWebViewPip) {
      final player = widget.desktopWebViewKey.currentState;
      player?.play();
      await player?.enterPictureInPicture();
      return;
    }
    if (!kIsWeb &&
        ((defaultTargetPlatform == TargetPlatform.android) ||
            (defaultTargetPlatform == TargetPlatform.windows))) {
      final entered = await NativePipService.enterPip();
      if (entered) return;
    }
    if (!mounted) return;
    widget.fullscreenManager.openPip(
      desktopPlayerBuilder: _buildPlayerWithOverlay,
      getExpandTooltip: () => widget.config.text.expandPlayerText,
      getCloseTooltip: () => widget.config.text.closeMiniPlayerText,
      textDirection: widget.config.text.resolveTextDirection(context),
      isPlaying: () => _isPlaying,
      progress: () => _pipProgress,
      onPlayPause: _togglePlayPause,
      onSeekBackward: () => _seekBy(-10),
      onSeekForward: () => _seekBy(10),
    );
  }

  Widget _buildPlayerWithOverlay() {
    return YouTubeDesktopPlayerWithOverlay(
      desktopWebViewKey: widget.desktopWebViewKey,
      videoId: widget.videoId,
      config: widget.config,
      fullscreenManager: widget.fullscreenManager,
      aspectRatio: widget.aspectRatio,
      isPlaying: _isPlaying,
      isHovered: _isHovered,
      seekDirection: _seekDirection,
      seekSeconds: _seekSeconds,
      pipProgress: _pipProgress,
      onTogglePlayPause: _togglePlayPause,
      onSeekBy: _seekBy,
      onToggleFullscreen: _toggleFullscreen,
      onTogglePip: _togglePip,
      onToggleMute: _toggleMute,
      onOpenFullscreen: _openFullscreen,
      onOpenPip: _openPip,
      onMouseActivity: _onMouseActivity,
      onMouseExit: () {
        if (_isPlaying && mounted) {
          _scheduleHideControls();
        }
      },
      onPositionUpdate: (pos, dur) {
        widget.fullscreenManager.currentPositionSeconds = pos;
        _rememberPlayback(pos, dur);
        if (widget.fullscreenManager.isInPip) {
          widget.fullscreenManager.markOverlaysNeedBuild();
        }
      },
      onPlayingStateChanged: (playing) {
        if (!mounted) return;
        setState(() {
          _isPlaying = playing;
          if (!playing) {
            _isHovered = true;
          }
        });
        if (!kIsWeb && (defaultTargetPlatform == TargetPlatform.android)) {
          NativePipService.updatePlaybackState(isPlaying: playing);
        }
        if (playing) {
          _scheduleHideControls();
        } else {
          _controlsHideTimer?.cancel();
        }
      },
      onControlsVisibilityChanged: _onControlsVisibilityChanged,
      onReady: widget.onReady,
      onPlayerStateChanged: widget.onPlayerStateChanged,
      onEnded: widget.onEnded,
      onTriggerSeekFeedback: _triggerSeekFeedback,
      isLive: widget.isLive,
      viewerCount: widget.viewerCount,
      liveBadgeBuilder: widget.liveBadgeBuilder,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (!kIsWeb && (defaultTargetPlatform == TargetPlatform.android)) {
      NativePipService.updatePlaybackState(isPlaying: false);
    }
    NativePipService.isInPip.removeListener(_onNativePipModeChanged);
    NativePipService.pipAction.removeListener(_onPipActionReceived);
    _seekResetTimer?.cancel();
    _controlsHideTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.fullscreenManager.isInFullscreen) {
      return const SizedBox.shrink();
    }

    if (widget.fullscreenManager.isInPip) {
      return YouTubeDesktopPipPlaceholder(
        onRestore: () => widget.fullscreenManager.closePip(pauseOnClose: false),
        restorePlayerText: widget.config.text.restorePlayerText,
      );
    }

    return _buildPlayerWithOverlay();
  }
}
