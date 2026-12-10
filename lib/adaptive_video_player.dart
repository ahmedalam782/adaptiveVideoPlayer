import 'package:material_ui/material_ui.dart';

import 'src/core/contracts/i_analytics_service.dart';
import 'src/core/contracts/i_fullscreen_service.dart';
import 'src/core/contracts/i_video_player_controller.dart';
import 'src/core/di/player_scope.dart';
import 'src/core/factory/player_controller_factory.dart';
import 'src/core/services/analytics_service.dart';
import 'src/core/services/fullscreen_service.dart';
import 'src/core/services/screen_protection_service.dart';
import 'src/core/widgets/protected_region.dart';
import 'src/normal_video_player/models/video_config.dart';
import 'src/normal_video_player/normal_video_player.dart';
import 'src/normal_video_player/widgets/hls_quality_resolver.dart';
import 'src/youtube_player/utils/player_utils.dart';
import 'src/youtube_player/youtube_video_player.dart';

// Public API Exports for SOLID, OOP, and Design Patterns architecture
export 'src/core/adapters/native_player_adapter.dart';
export 'src/core/adapters/youtube_player_adapter.dart';
export 'src/core/contracts/i_analytics_service.dart';
export 'src/core/contracts/i_fullscreen_service.dart';
export 'src/core/contracts/i_playback_controls.dart';
export 'src/core/contracts/i_quality_manageable.dart';
export 'src/core/contracts/i_subtitle_manageable.dart';
export 'src/core/contracts/i_video_player_controller.dart';
export 'src/core/contracts/i_volume_controls.dart';
export 'src/core/di/player_scope.dart';
export 'src/core/di/service_locator.dart';
export 'src/core/factory/player_controller_factory.dart';
export 'src/core/models/player_state.dart';
export 'src/core/extensions/player_context_extensions.dart';
export 'src/core/extensions/player_duration_extensions.dart';
export 'src/core/extensions/player_state_extensions.dart';
export 'src/core/mixins/controls_visibility_mixin.dart';
export 'src/core/mixins/volume_feedback_mixin.dart';
export 'src/core/constants/constants.dart';
export 'src/core/services/analytics_service.dart';
export 'src/core/services/fullscreen_service.dart';
export 'src/core/services/native_pip_service.dart';
export 'src/core/services/adaptive_video_preloader.dart';
export 'src/core/services/screen_protection_service.dart';
export 'src/feed/adaptive_audio_player.dart';
export 'src/feed/adaptive_reels_player.dart';
export 'src/feed/adaptive_stories_player.dart';
export 'src/feed/adaptive_video_preview.dart';
export 'src/feed/adaptive_video_slider.dart';
export 'src/feed/feed_models.dart';
export 'src/normal_video_player/adaptive_controls.dart'
    show AdaptiveControlsBuilder, SubtitleBuilder;
export 'src/normal_video_player/download/adaptive_download_list.dart';
export 'src/normal_video_player/models/video_config.dart';
export 'src/normal_video_player/normal_video_player.dart';
export 'src/normal_video_player/widgets/adaptive_audio_subtitles_popup.dart';
export 'src/normal_video_player/widgets/adaptive_bottom_bar.dart';
export 'src/normal_video_player/widgets/adaptive_circle_pill_button.dart';
export 'src/normal_video_player/widgets/adaptive_duration_display.dart';
export 'src/normal_video_player/widgets/adaptive_episodes_drawer.dart';
export 'src/normal_video_player/widgets/adaptive_inline_bottom_bar.dart';
export 'src/normal_video_player/widgets/adaptive_loop_toggle.dart';
export 'src/normal_video_player/widgets/adaptive_next_episode_button.dart';
export 'src/normal_video_player/widgets/adaptive_play_pause_button.dart';
export 'src/normal_video_player/widgets/adaptive_speed_stepper_popup.dart';
export 'src/normal_video_player/widgets/adaptive_stop_button.dart';
export 'src/normal_video_player/widgets/adaptive_subtitles_button.dart';
export 'src/normal_video_player/widgets/adaptive_volume_popup.dart';
export 'src/normal_video_player/widgets/adaptive_circular_percentage_loader.dart';
export 'src/normal_video_player/widgets/adaptive_buffering_indicator.dart';
export 'src/normal_video_player/widgets/normal_player_loading_widget.dart';
export 'src/normal_video_player/widgets/normal_mini_player_content.dart';
export 'src/normal_video_player/widgets/pip_circle_button.dart';
export 'src/normal_video_player/widgets/seek_feedback_icon.dart';
export 'src/platform_init.dart';
export 'src/normal_video_player/utils/cached_player_export.dart';
export 'src/normal_video_player/utils/cached_player_public.dart';
export 'src/youtube_player/cubit/youtube_player_cubit.dart';
export 'src/youtube_player/models/player_icon_config.dart';
export 'src/youtube_player/models/youtube_player_config.dart';
export 'src/youtube_player/utils/player_utils.dart';
export 'src/youtube_player/services/youtube_local_server_service.dart';
export 'src/youtube_player/views/youtube_desktop_player_view.dart';
export 'src/youtube_player/views/youtube_desktop_player_with_overlay.dart';
export 'src/youtube_player/widgets/player_controls.dart';
export 'src/youtube_player/widgets/player_error_widget.dart';
export 'src/youtube_player/widgets/player_loading_widget.dart';
export 'src/youtube_player/widgets/youtube_desktop_fullscreen_button.dart';
export 'src/youtube_player/widgets/youtube_desktop_pip_content.dart';
export 'src/youtube_player/widgets/youtube_desktop_pip_placeholder.dart';
export 'src/youtube_player/widgets/youtube_desktop_style_button.dart';
export 'src/youtube_player/widgets/youtube_live_badge.dart';
export 'src/youtube_player/widgets/youtube_replay_overlay.dart';
export 'src/youtube_player/widgets/youtube_web_iframe_view.dart';
export 'src/youtube_player/youtube_video_player.dart';

/// Adaptive video player that detects and plays both YouTube and normal videos (OCP, DIP, LSP).
///
/// Supports automatic strategy detection via [PlayerControllerFactory] and
/// Dependency Injection via [PlayerScope].
class AdaptiveVideoPlayer extends StatefulWidget {
  final VideoConfig config;
  final IVideoPlayerController? customController;
  final IFullscreenService? fullscreenService;
  final IAnalyticsService? analyticsService;
  final double? aspectRatio;

  const AdaptiveVideoPlayer({
    super.key,
    required this.config,
    this.customController,
    this.fullscreenService,
    this.analyticsService,
    this.aspectRatio,
  });

  @override
  State<AdaptiveVideoPlayer> createState() => _AdaptiveVideoPlayerState();
}

class _AdaptiveVideoPlayerState extends State<AdaptiveVideoPlayer> {
  bool _isYouTubeVideo = false;
  String? _youtubeVideoId;
  late final IFullscreenService _fullscreenService;
  late final IAnalyticsService _analyticsService;

  @override
  void initState() {
    super.initState();
    _fullscreenService =
        widget.fullscreenService ??
        widget.config.fullscreenService ??
        PlatformFullscreenService();
    _analyticsService =
        widget.analyticsService ??
        widget.config.analyticsService ??
        CallbackAnalyticsService(widget.config.onAnalyticsEvent);
    _detectVideoType();
    ScreenProtectionService.setScreenshotAction(
      widget.config.preventScreenCapture ? widget.config.onScreenshot : null,
    );
    if (widget.config.preventScreenCapture) {
      ScreenProtectionService.registerOwner(this);
    }
  }

  @override
  void didUpdateWidget(covariant AdaptiveVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.config.videoUrl != widget.config.videoUrl) _detectVideoType();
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
  }

  @override
  void dispose() {
    ScreenProtectionService.setScreenshotAction(null);
    ScreenProtectionService.unregisterOwner(this);
    _fullscreenService.dispose();
    super.dispose();
  }

  /// Where player events go, or `null` when nothing listens.
  void Function(String event, Map<String, dynamic> data)? get _events {
    final custom = widget.analyticsService ?? widget.config.analyticsService;
    if (custom != null) return (event, data) => custom.logEvent(event, data);
    return widget.config.onAnalyticsEvent;
  }

  /// Detects if the video URL is a YouTube video
  void _detectVideoType() {
    final videoId = PlayerUtils.extractVideoId(widget.config.videoUrl);
    _isYouTubeVideo = videoId != null && videoId.isNotEmpty;
    _youtubeVideoId = _isYouTubeVideo ? videoId : null;
  }

  @override
  Widget build(BuildContext context) {
    // If a custom polymorphic controller is injected, render it directly
    if (widget.customController != null) {
      return PlayerScope(
        controller: widget.customController!,
        fullscreenService: _fullscreenService,
        analyticsService: _analyticsService,
        child: widget.customController!.buildVideoView(context),
      );
    }

    if (_isYouTubeVideo && _youtubeVideoId != null) {
      // Use YouTubeVideoPlayer for YouTube videos
      return YouTubeVideoPlayer(
        key: ValueKey(_youtubeVideoId),
        videoSource: _youtubeVideoId!,
        config: widget.config.playerConfig,
        viewerCount: widget.config.viewerCount,
        isLive: widget.config.isLive,
        loadingBuilder: widget.config.loadingBuilder,
        errorBuilder: widget.config.errorBuilder,
        aspectRatio: widget.aspectRatio ?? widget.config.aspectRatio,
        onAnalyticsEvent: _events,
      );
    }

    // For normal videos, use NormalVideoPlayer
    var effectiveConfig =
        (widget.aspectRatio != null &&
            widget.aspectRatio != widget.config.aspectRatio)
        ? widget.config.copyWith(aspectRatio: widget.aspectRatio)
        : widget.config;
    if (widget.analyticsService != null ||
        widget.config.analyticsService != null) {
      effectiveConfig = effectiveConfig.copyWith(onAnalyticsEvent: _events);
    }

    return ProtectedRegion(
      enabled: widget.config.preventScreenCapture,
      child: HlsQualityResolver(
        config: effectiveConfig,
        builder: (context, config) => NormalVideoPlayer(config: config),
      ),
    );
  }
}
