/// Configuration model for player playback behaviors (SRP)
class PlayerPlaybackConfig {
  /// Whether to auto-play the video
  final bool autoPlay;

  /// Whether to loop the video
  final bool loop;

  /// Whether to mute the video initially
  final bool mute;

  /// Whether to force HD quality
  final bool forceHD;

  /// Whether to enable captions
  final bool enableCaption;

  /// Whether to force desktop mode on mobile
  final bool forceDesktopMode;

  /// Whether to allow opening external links
  final bool allowExternalLinks;

  /// Optional initial playback speed (e.g. 1.0, 1.5, 2.0)
  final double? playbackSpeed;

  /// Whether the timeline runs from the right in Arabic.
  ///
  /// Off by default, so media controls run left to right in every language.
  final bool mirrorProgressBarInRtl;

  /// How long the "next episode" button takes to fill before the player moves
  /// on by itself. The card shows in the last 20 seconds; "Watch credits"
  /// cancels it. `null`, the default, never moves on by itself. Direct videos
  /// only; YouTube links have no card.
  final Duration? nextEpisodeCountdown;

  const PlayerPlaybackConfig({
    this.autoPlay = false,
    this.loop = false,
    this.mute = false,
    this.forceHD = false,
    this.enableCaption = false,
    this.forceDesktopMode = false,
    this.allowExternalLinks = true,
    this.playbackSpeed,
    this.mirrorProgressBarInRtl = false,
    this.nextEpisodeCountdown,
  });

  /// Convenience getter for mute state
  bool get isMuted => mute;

  /// Creates a copy with updated values
  PlayerPlaybackConfig copyWith({
    bool? autoPlay,
    bool? loop,
    bool? mute,
    bool? forceHD,
    bool? enableCaption,
    bool? forceDesktopMode,
    bool? allowExternalLinks,
    double? playbackSpeed,
    bool? mirrorProgressBarInRtl,
    Duration? nextEpisodeCountdown,
  }) {
    return PlayerPlaybackConfig(
      autoPlay: autoPlay ?? this.autoPlay,
      loop: loop ?? this.loop,
      mute: mute ?? this.mute,
      forceHD: forceHD ?? this.forceHD,
      enableCaption: enableCaption ?? this.enableCaption,
      forceDesktopMode: forceDesktopMode ?? this.forceDesktopMode,
      allowExternalLinks: allowExternalLinks ?? this.allowExternalLinks,
      playbackSpeed: playbackSpeed ?? this.playbackSpeed,
      mirrorProgressBarInRtl:
          mirrorProgressBarInRtl ?? this.mirrorProgressBarInRtl,
      nextEpisodeCountdown: nextEpisodeCountdown ?? this.nextEpisodeCountdown,
    );
  }
}
