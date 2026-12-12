import 'package:flutter/foundation.dart';

/// Configuration model for player control visibility and timeout settings (SRP)
class PlayerVisibilityConfig {
  /// Whether to show video controls
  final bool showControls;

  /// Whether to show fullscreen button
  final bool showFullscreenButton;

  /// Whether to show settings button
  final bool showSettingsButton;

  final bool? _showMiniPlayerButton;

  /// Whether to show miniplayer (Picture-in-Picture) button.
  ///
  /// Defaults to `true` on Windows, Web, and macOS only.
  /// On other platforms (e.g. Android & iOS), the PiP button is hidden by default
  /// because automatic background PiP activates when leaving the app.
  bool get showMiniPlayerButton {
    if (_showMiniPlayerButton != null) {
      return _showMiniPlayerButton;
    }
    if (kIsWeb) return true;
    return defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS;
  }

  /// The YouTube player's Picture-in-Picture button.
  ///
  /// It follows [showMiniPlayerButton], except on iPhone, where it is on by
  /// default. iOS starts Picture-in-Picture reliably only from a tap while the
  /// app is on the screen; the automatic start when the viewer leaves the app
  /// can be refused. Set `showMiniPlayerButton: false` to hide it there too.
  bool get showYouTubePipButton {
    final explicit = _showMiniPlayerButton;
    if (explicit != null) return explicit;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) return true;
    return showMiniPlayerButton;
  }

  /// Whether to show volume / mute control button
  final bool showVolumeButton;

  /// Whether to show time duration display (position / duration)
  final bool showTimeDisplay;

  /// Whether to show timeline progress bar slider
  final bool showProgressBar;

  /// Whether to show center play/pause indicator overlay
  final bool showCenterPlayPause;

  /// Whether to show LIVE status indicator badge
  final bool showLiveBadge;

  /// Whether to show auto play setting in settings sheet
  final bool showAutoPlaySetting;

  /// Whether to show loop video setting in settings sheet
  final bool showLoopSetting;

  /// Whether to show force HD quality setting in settings sheet
  final bool showForceHDSetting;

  /// Whether to show enable captions setting in settings sheet
  final bool showCaptionsSetting;

  /// Whether to show mute audio setting in settings sheet
  final bool showMuteSetting;

  /// Whether to show quality / resolution setting in settings sheet
  final bool showQualitySetting;

  /// Whether to show subtitles setting in settings sheet
  final bool showSubtitlesSetting;

  /// Whether to show playback speed setting in settings sheet
  final bool showPlaybackSpeedSetting;

  /// Whether to show the chapter title in the bottom bar time display
  final bool showChapterTitle;

  /// Whether to show volume HUD feedback on volume adjustment
  final bool showVolumeFeedback;

  /// Whether to show -10s and +10s seek buttons in bottom controls
  final bool showSkipButtons;

  /// Whether to show dedicated stop button in bottom controls
  final bool showStopButton;

  /// Duration to seek when skip buttons are tapped (default 10s)
  final Duration skipDuration;

  /// Timeout duration before controls automatically hide
  final Duration controlsHideTimeout;

  /// Timeout duration for volume feedback HUD overlay
  final Duration volumeFeedbackTimeout;

  /// Whether double clicking with mouse toggles fullscreen (default true)
  final bool doubleClickToggleFullscreen;

  /// Whether single clicking/tapping the video toggles play and pause (default true)
  final bool clickToPlayPause;

  /// Whether to show the Next Episode button (>|)
  final bool showNextEpisodeButton;

  /// Whether to show the Episodes drawer/list button
  final bool showEpisodesButton;

  /// Whether to show the Audio & Subtitles dual popup button
  final bool showAudioSubtitlesButton;

  /// Whether to show dedicated Playback Speed stepper button
  final bool showSpeedButton;

  /// Whether to show the centered video/episode title in bottom bar
  final bool showCenteredTitle;

  /// Whether to show the countdown remaining duration on timeline (e.g. 45:30)
  final bool showRemainingDuration;

  /// Whether secondary action buttons (Settings, MiniPlayer, Episodes, Audio/Subtitles, Speed)
  /// should be displayed in the top bar (top end of the video) instead of crowding the bottom bar.
  final bool showActionsInTopBar;

  /// Whether the phone headline is shown.
  final bool showTitle;

  /// Whether the phone lock button is shown.
  final bool showScreenLockButton;

  /// Whether the phone brightness slider is shown.
  final bool showBrightnessSlider;

  /// Whether the end-of-episode prompt is shown on a phone.
  final bool showNextEpisodePrompt;

  /// Whether replay and next are offered when the video ends.
  final bool showEndScreen;

  /// Whether "Watch credits" is shown inside the end-of-episode prompt.
  final bool showWatchCreditsButton;

  /// Whether the double-tap seek ripple is shown.
  final bool showSeekFeedback;

  /// Whether holding the video plays at 2x and shows the speed badge.
  final bool showHoldToSpeed;

  /// Whether the back button is shown in the window top bar.
  final bool showBackButton;

  const PlayerVisibilityConfig({
    this.showControls = true,
    this.showFullscreenButton = true,
    this.showSettingsButton = true,
    this._showMiniPlayerButton,
    this.showVolumeButton = true,
    this.showTimeDisplay = true,
    this.showProgressBar = true,
    this.showCenterPlayPause = true,
    this.showLiveBadge = true,
    this.showAutoPlaySetting = true,
    this.showLoopSetting = true,
    this.showForceHDSetting = true,
    this.showCaptionsSetting = true,
    this.showMuteSetting = true,
    this.showQualitySetting = true,
    this.showSubtitlesSetting = true,
    this.showPlaybackSpeedSetting = true,
    this.showChapterTitle = true,
    this.showVolumeFeedback = true,
    this.showSkipButtons = true,
    this.showStopButton = false,
    this.doubleClickToggleFullscreen = true,
    this.clickToPlayPause = true,
    this.showNextEpisodeButton = true,
    this.showEpisodesButton = true,
    this.showAudioSubtitlesButton = true,
    this.showSpeedButton = true,
    this.showCenteredTitle = true,
    this.showRemainingDuration = true,
    this.showActionsInTopBar = false,
    this.showTitle = true,
    this.showScreenLockButton = true,
    this.showBrightnessSlider = true,
    this.showNextEpisodePrompt = true,
    this.showEndScreen = true,
    this.showWatchCreditsButton = true,
    this.showSeekFeedback = true,
    this.showHoldToSpeed = true,
    this.showBackButton = false,
    this.skipDuration = const Duration(seconds: 10),
    this.controlsHideTimeout = const Duration(seconds: 3),
    this.volumeFeedbackTimeout = const Duration(milliseconds: 1200),
  });

  /// Creates a copy with updated values
  PlayerVisibilityConfig copyWith({
    bool? showControls,
    bool? showFullscreenButton,
    bool? showSettingsButton,
    bool? showMiniPlayerButton,
    bool? showVolumeButton,
    bool? showTimeDisplay,
    bool? showProgressBar,
    bool? showCenterPlayPause,
    bool? showLiveBadge,
    bool? showAutoPlaySetting,
    bool? showLoopSetting,
    bool? showForceHDSetting,
    bool? showCaptionsSetting,
    bool? showMuteSetting,
    bool? showQualitySetting,
    bool? showSubtitlesSetting,
    bool? showPlaybackSpeedSetting,
    bool? showChapterTitle,
    bool? showVolumeFeedback,
    bool? showSkipButtons,
    bool? showStopButton,
    bool? doubleClickToggleFullscreen,
    bool? clickToPlayPause,
    bool? showNextEpisodeButton,
    bool? showEpisodesButton,
    bool? showAudioSubtitlesButton,
    bool? showSpeedButton,
    bool? showCenteredTitle,
    bool? showRemainingDuration,
    bool? showActionsInTopBar,
    bool? showTitle,
    bool? showScreenLockButton,
    bool? showBrightnessSlider,
    bool? showNextEpisodePrompt,
    bool? showEndScreen,
    bool? showWatchCreditsButton,
    bool? showSeekFeedback,
    bool? showHoldToSpeed,
    bool? showBackButton,
    Duration? skipDuration,
    Duration? controlsHideTimeout,
    Duration? volumeFeedbackTimeout,
  }) {
    return PlayerVisibilityConfig(
      showControls: showControls ?? this.showControls,
      showFullscreenButton: showFullscreenButton ?? this.showFullscreenButton,
      showSettingsButton: showSettingsButton ?? this.showSettingsButton,
      showMiniPlayerButton: showMiniPlayerButton ?? _showMiniPlayerButton,
      showVolumeButton: showVolumeButton ?? this.showVolumeButton,
      showTimeDisplay: showTimeDisplay ?? this.showTimeDisplay,
      showProgressBar: showProgressBar ?? this.showProgressBar,
      showCenterPlayPause: showCenterPlayPause ?? this.showCenterPlayPause,
      showLiveBadge: showLiveBadge ?? this.showLiveBadge,
      showAutoPlaySetting: showAutoPlaySetting ?? this.showAutoPlaySetting,
      showLoopSetting: showLoopSetting ?? this.showLoopSetting,
      showForceHDSetting: showForceHDSetting ?? this.showForceHDSetting,
      showCaptionsSetting: showCaptionsSetting ?? this.showCaptionsSetting,
      showMuteSetting: showMuteSetting ?? this.showMuteSetting,
      showQualitySetting: showQualitySetting ?? this.showQualitySetting,
      showSubtitlesSetting: showSubtitlesSetting ?? this.showSubtitlesSetting,
      showPlaybackSpeedSetting:
          showPlaybackSpeedSetting ?? this.showPlaybackSpeedSetting,
      showChapterTitle: showChapterTitle ?? this.showChapterTitle,
      showVolumeFeedback: showVolumeFeedback ?? this.showVolumeFeedback,
      showSkipButtons: showSkipButtons ?? this.showSkipButtons,
      showStopButton: showStopButton ?? this.showStopButton,
      doubleClickToggleFullscreen:
          doubleClickToggleFullscreen ?? this.doubleClickToggleFullscreen,
      clickToPlayPause: clickToPlayPause ?? this.clickToPlayPause,
      showNextEpisodeButton:
          showNextEpisodeButton ?? this.showNextEpisodeButton,
      showEpisodesButton: showEpisodesButton ?? this.showEpisodesButton,
      showAudioSubtitlesButton:
          showAudioSubtitlesButton ?? this.showAudioSubtitlesButton,
      showSpeedButton: showSpeedButton ?? this.showSpeedButton,
      showCenteredTitle: showCenteredTitle ?? this.showCenteredTitle,
      showRemainingDuration:
          showRemainingDuration ?? this.showRemainingDuration,
      showActionsInTopBar: showActionsInTopBar ?? this.showActionsInTopBar,
      showTitle: showTitle ?? this.showTitle,
      showScreenLockButton: showScreenLockButton ?? this.showScreenLockButton,
      showBrightnessSlider: showBrightnessSlider ?? this.showBrightnessSlider,
      showNextEpisodePrompt:
          showNextEpisodePrompt ?? this.showNextEpisodePrompt,
      showEndScreen: showEndScreen ?? this.showEndScreen,
      showWatchCreditsButton:
          showWatchCreditsButton ?? this.showWatchCreditsButton,
      showSeekFeedback: showSeekFeedback ?? this.showSeekFeedback,
      showHoldToSpeed: showHoldToSpeed ?? this.showHoldToSpeed,
      showBackButton: showBackButton ?? this.showBackButton,
      skipDuration: skipDuration ?? this.skipDuration,
      controlsHideTimeout: controlsHideTimeout ?? this.controlsHideTimeout,
      volumeFeedbackTimeout:
          volumeFeedbackTimeout ?? this.volumeFeedbackTimeout,
    );
  }
}
