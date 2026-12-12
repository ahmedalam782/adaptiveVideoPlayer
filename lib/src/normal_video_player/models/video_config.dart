import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import '../../core/contracts/i_analytics_service.dart';
import '../../core/contracts/i_fullscreen_service.dart';
import '../../core/mixins/volume_feedback_mixin.dart';
import '../../youtube_player/models/youtube_player_config.dart';
import '../../youtube_player/utils/player_utils.dart';
import '../adaptive_controls.dart';
import '../watch/adaptive_player_controller.dart';
import 'audio_track.dart';
import 'subtitle_track.dart';
import 'video_chapter.dart';
import 'video_episode.dart';
import 'video_file_extension.dart';
import 'video_quality.dart';
import 'video_source_type.dart';
import '../download/video_download.dart';
import 'extra_options.dart';
import 'watch_options.dart';
import '../utils/video_player_web_safe.dart';

export '../watch/adaptive_player_controller.dart';
export 'audio_track.dart';
export 'subtitle_track.dart';
export 'video_chapter.dart';
export 'video_episode.dart';
export 'video_file_extension.dart';
export 'video_quality.dart';
export 'video_source_type.dart';
export '../download/video_download.dart';
export 'extra_options.dart';
export 'watch_options.dart';

/// Configuration model for the adaptive video player
class VideoConfig {
  /// Video source URL
  final String videoUrl;

  /// Whether the video is a local file
  final bool isFile;

  /// Whether the video is a live stream (disables seek controls and shows LIVE indicator)
  final bool isLive;

  /// Video bytes for in-memory videos
  final Uint8List? videoBytes;

  /// External list of qualities / sources for resolution picker
  final List<VideoQuality>? qualities;

  /// Initial quality if qualities list is provided
  final VideoQuality? initialQuality;

  /// External list of subtitle tracks
  final List<SubtitleTrack>? subtitles;

  /// Initial subtitle track to activate
  final SubtitleTrack? initialSubtitle;

  /// Optional list of timeline chapters (similar to YouTube chapters)
  final List<VideoChapter>? chapters;

  /// Custom ui builder for rendering over the video
  final AdaptiveControlsBuilder? controlsBuilder;

  /// Custom builder for subtitles layer
  final SubtitleBuilder? subtitleBuilder;

  /// Custom builder for volume feedback overlay HUD
  final VolumeFeedbackBuilder? volumeFeedbackBuilder;

  /// Custom loading widget builder
  final Widget Function(BuildContext context)? loadingBuilder;

  /// Custom error widget builder
  final Widget Function(BuildContext context, String errorMessage)?
  errorBuilder;

  /// Optional custom fullscreen service injection (DIP)
  final IFullscreenService? fullscreenService;

  /// Optional custom analytics service injection (DIP)
  final IAnalyticsService? analyticsService;

  /// Optional viewer count to display when stream is live
  final String? viewerCount;

  /// Analytics hook for external tracking of video events
  final void Function(String event, Map<String, dynamic> data)?
  onAnalyticsEvent;

  /// Optional explicit video file extension (e.g. VideoFileExtension.hls for extensionless streams)
  final VideoFileExtension? extension;

  /// Optional explicit video source type (e.g. VideoSourceType.network)
  final VideoSourceType? sourceType;

  /// Optional aspect ratio override for the video player (e.g. 16/9, 9/16).
  /// If null, automatically uses the video's natural aspect ratio.
  final double? aspectRatio;

  /// Optional title for the video/episode (displayed in bottom bar or top bar)
  final String? title;

  /// Optional list of episodes for series/season drawer
  final List<VideoEpisode>? episodes;

  /// Current active episode
  final VideoEpisode? currentEpisode;

  /// Callback when an episode is selected from the drawer
  final void Function(VideoEpisode episode)? onEpisodeSelected;

  /// Callback when the Next Episode button (>|) is tapped
  final VoidCallback? onNextEpisode;

  /// Optional list of available audio tracks (languages / audio descriptions)
  final List<AudioTrack>? audioTracks;

  /// Currently selected audio track
  final AudioTrack? currentAudioTrack;

  /// Callback when an audio track is selected
  final void Function(AudioTrack audioTrack)? onAudioTrackSelected;

  /// Optional preloaded controller for instant zero-latency playback startup
  final VideoPlayerController? preloadedController;

  /// Optional flag to enable local disk caching of network video files using
  /// [CachedVideoPlayerPlus]. When enabled, videos are cached locally for
  /// instant startup on subsequent playbacks and offline viewing. Defaults to `false`.
  final bool enableCache;

  /// Whether to prevent screen recording and screenshots.
  ///
  /// When set to `true`, native OS security protections are engaged (such as
  /// Android `FLAG_SECURE` and Windows `SetWindowDisplayAffinity(WDA_MONITOR)`),
  /// causing the window/player to appear as a black surface in screenshots and screen recordings.
  /// When set to `false`, screen capturing functions normally.
  /// Defaults to `false`.
  final bool preventScreenCapture;

  /// Reads the qualities from an HLS (`.m3u8`) master playlist when
  /// [qualities] is not given, and shows them in the quality list with
  /// "Auto" first. Set to `false` to keep the list empty.
  ///
  /// On the web the server must allow this site to read the playlist (CORS);
  /// otherwise the player simply plays without a list.
  final bool autoHlsQualities;

  /// Gives a fresh address each time the player opens [videoUrl] again, for a
  /// link that stops working after seconds or minutes (a signed or tokened
  /// live stream). It runs when the video is retried or reconnected, not for
  /// a quality picked from [qualities].
  final Future<String> Function()? freshUrl;

  /// Runs when a screenshot or recording attempt is detected.
  ///
  /// Used only while [preventScreenCapture] is `true`. Leave this null when
  /// you do not want an extra action.
  final VoidCallback? onScreenshot;

  /// Whether to automatically transition to Picture-in-Picture mode when the app is backgrounded
  /// while playing. Defaults to `true`.
  final bool autoPipOnBackground;

  /// Sent with every request for the video, such as an `Authorization` token.
  /// A browser cannot add them, so use a signed link on the web.
  final Map<String, String>? headers;

  /// Where the viewer stopped last time. Direct videos only, not YouTube.
  final Duration? startAt;

  /// Whether [startAt] asks "resume or start over" or just jumps there.
  final bool askBeforeResume;

  /// Runs about once a second while the video moves, so you can save the place.
  final void Function(Duration position, Duration total)? onProgress;

  /// Runs when the video reaches its end.
  final VoidCallback? onCompleted;

  /// Picture shown until the video first plays.
  final ImageProvider? poster;

  /// Faint text over the video, usually the viewer's name.
  final VideoWatermark? watermark;

  /// Locks the video after the free part.
  final FreePreview? preview;

  /// Offers "Skip intro" while the video is inside this range.
  final SkipRange? skipIntro;

  /// Your own content, such as a question, at set times.
  final List<VideoCue>? cues;

  /// Your picture for a time, shown while the viewer moves the progress bar.
  /// Without it the player draws the frame itself for network videos.
  final ImageProvider? Function(Duration position)? seekThumbnail;

  /// Your own buttons, such as download or share.
  final List<PlayerButton>? buttons;

  /// Video ads before and during the video. Direct videos only.
  final List<VideoAd>? ads;

  /// Your banners over the video at set times.
  final List<VideoBanner>? banners;

  /// Adds a download button for this video.
  final VideoDownload? download;

  /// Adds a button to play on a TV, using your casting library.
  final CastConfig? cast;

  /// Asks you whether this device may play, before it does.
  final DrmConfig? drm;

  /// Drives the player from outside it.
  final AdaptivePlayerController? controller;

  /// Complete player configuration using YouTube models
  final YouTubePlayerConfig playerConfig;

  const VideoConfig({
    required this.videoUrl,
    this.isFile = false,
    this.isLive = false,
    this.videoBytes,
    this.qualities,
    this.initialQuality,
    this.subtitles,
    this.initialSubtitle,
    this.chapters,
    this.controlsBuilder,
    this.subtitleBuilder,
    this.volumeFeedbackBuilder,
    this.loadingBuilder,
    this.errorBuilder,
    this.fullscreenService,
    this.analyticsService,
    this.viewerCount,
    this.onAnalyticsEvent,
    this.extension,
    this.sourceType,
    this.aspectRatio,
    this.title,
    this.episodes,
    this.currentEpisode,
    this.onEpisodeSelected,
    this.onNextEpisode,
    this.audioTracks,
    this.currentAudioTrack,
    this.onAudioTrackSelected,
    this.preloadedController,
    this.enableCache = false,
    this.preventScreenCapture = false,
    this.autoHlsQualities = true,
    this.freshUrl,
    this.onScreenshot,
    this.autoPipOnBackground = true,
    this.headers,
    this.startAt,
    this.askBeforeResume = true,
    this.onProgress,
    this.onCompleted,
    this.poster,
    this.watermark,
    this.preview,
    this.skipIntro,
    this.cues,
    this.seekThumbnail,
    this.buttons,
    this.ads,
    this.banners,
    this.download,
    this.cast,
    this.drm,
    this.controller,
    this.playerConfig = const YouTubePlayerConfig(),
  });

  // Convenience getters
  PlayerStyleConfig get styling => playerConfig.style;
  PlayerIconConfig get icons => playerConfig.style.icons;
  PlayerTextConfig get messages => playerConfig.text;
  PlayerVisibilityConfig get visibility => playerConfig.visibility;
  PlayerPlaybackConfig get playback => playerConfig.playback;

  /// Whether this video configuration targets a YouTube video URL
  bool get isYouTube => PlayerUtils.isYouTubeUrl(videoUrl);

  VideoConfig copyWith({
    String? videoUrl,
    bool? isFile,
    bool? isLive,
    Uint8List? videoBytes,
    List<VideoQuality>? qualities,
    VideoQuality? initialQuality,
    List<SubtitleTrack>? subtitles,
    SubtitleTrack? initialSubtitle,
    List<VideoChapter>? chapters,
    AdaptiveControlsBuilder? controlsBuilder,
    SubtitleBuilder? subtitleBuilder,
    VolumeFeedbackBuilder? volumeFeedbackBuilder,
    Widget Function(BuildContext context)? loadingBuilder,
    Widget Function(BuildContext context, String errorMessage)? errorBuilder,
    IFullscreenService? fullscreenService,
    IAnalyticsService? analyticsService,
    String? viewerCount,
    void Function(String event, Map<String, dynamic> data)? onAnalyticsEvent,
    VideoFileExtension? extension,
    VideoSourceType? sourceType,
    double? aspectRatio,
    String? title,
    List<VideoEpisode>? episodes,
    VideoEpisode? currentEpisode,
    void Function(VideoEpisode episode)? onEpisodeSelected,
    VoidCallback? onNextEpisode,
    List<AudioTrack>? audioTracks,
    AudioTrack? currentAudioTrack,
    void Function(AudioTrack audioTrack)? onAudioTrackSelected,
    VideoPlayerController? preloadedController,
    bool? enableCache,
    bool? preventScreenCapture,
    bool? autoHlsQualities,
    Future<String> Function()? freshUrl,
    VoidCallback? onScreenshot,
    bool? autoPipOnBackground,
    Map<String, String>? headers,
    Duration? startAt,
    bool? askBeforeResume,
    void Function(Duration position, Duration total)? onProgress,
    VoidCallback? onCompleted,
    ImageProvider? poster,
    VideoWatermark? watermark,
    FreePreview? preview,
    SkipRange? skipIntro,
    List<VideoCue>? cues,
    ImageProvider? Function(Duration position)? seekThumbnail,
    List<PlayerButton>? buttons,
    List<VideoAd>? ads,
    List<VideoBanner>? banners,
    VideoDownload? download,
    CastConfig? cast,
    DrmConfig? drm,
    AdaptivePlayerController? controller,
    YouTubePlayerConfig? playerConfig,
  }) {
    return VideoConfig(
      videoUrl: videoUrl ?? this.videoUrl,
      isFile: isFile ?? this.isFile,
      isLive: isLive ?? this.isLive,
      videoBytes: videoBytes ?? this.videoBytes,
      qualities: qualities ?? this.qualities,
      initialQuality: initialQuality ?? this.initialQuality,
      subtitles: subtitles ?? this.subtitles,
      initialSubtitle: initialSubtitle ?? this.initialSubtitle,
      chapters: chapters ?? this.chapters,
      controlsBuilder: controlsBuilder ?? this.controlsBuilder,
      subtitleBuilder: subtitleBuilder ?? this.subtitleBuilder,
      volumeFeedbackBuilder:
          volumeFeedbackBuilder ?? this.volumeFeedbackBuilder,
      loadingBuilder: loadingBuilder ?? this.loadingBuilder,
      errorBuilder: errorBuilder ?? this.errorBuilder,
      fullscreenService: fullscreenService ?? this.fullscreenService,
      analyticsService: analyticsService ?? this.analyticsService,
      viewerCount: viewerCount ?? this.viewerCount,
      onAnalyticsEvent: onAnalyticsEvent ?? this.onAnalyticsEvent,
      extension: extension ?? this.extension,
      sourceType: sourceType ?? this.sourceType,
      aspectRatio: aspectRatio ?? this.aspectRatio,
      title: title ?? this.title,
      episodes: episodes ?? this.episodes,
      currentEpisode: currentEpisode ?? this.currentEpisode,
      onEpisodeSelected: onEpisodeSelected ?? this.onEpisodeSelected,
      onNextEpisode: onNextEpisode ?? this.onNextEpisode,
      audioTracks: audioTracks ?? this.audioTracks,
      currentAudioTrack: currentAudioTrack ?? this.currentAudioTrack,
      onAudioTrackSelected: onAudioTrackSelected ?? this.onAudioTrackSelected,
      preloadedController: preloadedController ?? this.preloadedController,
      enableCache: enableCache ?? this.enableCache,
      preventScreenCapture: preventScreenCapture ?? this.preventScreenCapture,
      autoHlsQualities: autoHlsQualities ?? this.autoHlsQualities,
      freshUrl: freshUrl ?? this.freshUrl,
      onScreenshot: onScreenshot ?? this.onScreenshot,
      autoPipOnBackground: autoPipOnBackground ?? this.autoPipOnBackground,
      headers: headers ?? this.headers,
      startAt: startAt ?? this.startAt,
      askBeforeResume: askBeforeResume ?? this.askBeforeResume,
      onProgress: onProgress ?? this.onProgress,
      onCompleted: onCompleted ?? this.onCompleted,
      poster: poster ?? this.poster,
      watermark: watermark ?? this.watermark,
      preview: preview ?? this.preview,
      skipIntro: skipIntro ?? this.skipIntro,
      cues: cues ?? this.cues,
      seekThumbnail: seekThumbnail ?? this.seekThumbnail,
      buttons: buttons ?? this.buttons,
      ads: ads ?? this.ads,
      banners: banners ?? this.banners,
      download: download ?? this.download,
      cast: cast ?? this.cast,
      drm: drm ?? this.drm,
      controller: controller ?? this.controller,
      playerConfig: playerConfig ?? this.playerConfig,
    );
  }
}
