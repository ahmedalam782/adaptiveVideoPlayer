import 'dart:developer';

import 'package:material_ui/material_ui.dart';

import '../core/extensions/player_duration_extensions.dart';
import '../core/widgets/player_glyphs.dart';
import '../core/widgets/player_tokens.dart';
import '../normal_video_player/models/video_config.dart';
import '../normal_video_player/utils/video_format_hint.dart';
import '../normal_video_player/utils/video_player_web_safe.dart';
import '../normal_video_player/watch/player_custom_buttons.dart';
import '../normal_video_player/watch/watch_overlays.dart';
import '../normal_video_player/watch/watch_scope.dart';
import '../normal_video_player/watch/watch_session.dart';

/// A player for sound only, such as a podcast episode.
///
/// It takes the same [VideoConfig] as the video player. The values that make
/// sense without a picture are used: `videoUrl`, `headers`, `title`,
/// `startAt`, `onProgress`, `onCompleted`, `controller`, `buttons`, `preview`,
/// `cues`, `ads`, `download`, `cast`, `drm`, `playerConfig.playback` and the
/// texts. [startAt] jumps without asking.
class AdaptiveAudioPlayer extends StatefulWidget {
  final VideoConfig config;
  final ImageProvider? artwork;

  /// The name of the show, under the title.
  final String? subtitle;

  const AdaptiveAudioPlayer({
    super.key,
    required this.config,
    this.artwork,
    this.subtitle,
  });

  @override
  State<AdaptiveAudioPlayer> createState() => _AdaptiveAudioPlayerState();
}

class _AdaptiveAudioPlayerState extends State<AdaptiveAudioPlayer> {
  late final WatchSession _watch = WatchSession(_quiet);
  VideoPlayerController? _audio;
  bool _failed = false;

  VideoConfig get _quiet => widget.config.copyWith(askBeforeResume: false);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(AdaptiveAudioPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    _watch.config = _quiet;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _watch.configChanged();
    });
    if (oldWidget.config.controller != widget.config.controller) {
      oldWidget.config.controller?.detach();
      _connect();
    }
    if (oldWidget.config.videoUrl != widget.config.videoUrl) {
      _watch.reset();
      _load();
    }
  }

  @override
  void dispose() {
    widget.config.controller?.detach();
    _audio?.dispose();
    _watch.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final config = widget.config;
    final old = _audio;
    final next = VideoPlayerController.networkUrl(
      Uri.parse(config.videoUrl),
      httpHeaders: config.headers ?? const {},
      formatHint: videoFormatHint(config.videoUrl, config.extension),
      videoPlayerOptions: VideoPlayerOptions(allowBackgroundPlayback: true),
    );
    setState(() {
      _audio = next;
      _failed = false;
    });
    await old?.dispose();
    try {
      await next.initialize().timeout(const Duration(seconds: 30));
      if (!mounted || _audio != next) return;
      final playback = config.playback;
      final startAt = config.startAt;
      if (startAt != null && startAt < next.value.duration) {
        await next.seekTo(startAt);
      }
      await next.setLooping(playback.loop);
      if (playback.isMuted) await next.setVolume(0);
      final speed = playback.playbackSpeed;
      if (speed != null && speed > 0) await next.setPlaybackSpeed(speed);
      _watch.watch(next);
      _connect();
      if (playback.autoPlay && !_watch.holding) await next.play();
    } catch (error) {
      log('Audio failed: $error');
      if (!mounted || _audio != next) return;
      _failed = true;
    }
    if (mounted) setState(() {});
  }

  void _connect() {
    final audio = _audio;
    if (audio == null || !audio.value.isInitialized) return;
    widget.config.controller?.attach(audio, pause: audio.pause);
  }

  @override
  Widget build(BuildContext context) {
    final config = widget.config;
    final messages = config.messages.resolveFor(context);
    final audio = _audio;
    final body = Directionality(
      textDirection: messages.resolveTextDirection(context),
      child: Material(
        color: const Color(0xFF0E1015),
        child: Center(
          child: _failed || audio == null
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 10,
                  children: [
                    Text(
                      messages.videoLoadFailedText,
                      style: const TextStyle(color: Colors.white),
                    ),
                    WatchButton(
                      label: messages.retryText,
                      solid: true,
                      onPressed: _load,
                    ),
                  ],
                )
              : FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: SizedBox(
                      width: 280,
                      child: ValueListenableBuilder<VideoPlayerValue>(
                        valueListenable: audio,
                        builder: (context, value, _) => _AudioBody(
                          player: widget,
                          audio: audio,
                          value: value,
                        ),
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
    return WatchScope(
      session: _watch,
      child: Stack(
        children: [
          body,
          // The lock, a question, an ad or the TV, over the whole player.
          Positioned.fill(
            child: ListenableBuilder(
              listenable: _watch,
              builder: (context, _) =>
                  WatchOverlays.covers(_watch, showEndScreen: false)
                  ? Directionality(
                      textDirection: messages.resolveTextDirection(context),
                      child: WatchOverlays(
                        session: _watch,
                        messages: messages,
                        isFullScreen: false,
                        showEndScreen: false,
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }
}

class _AudioBody extends StatelessWidget {
  final AdaptiveAudioPlayer player;
  final VideoPlayerController audio;
  final VideoPlayerValue value;

  const _AudioBody({
    required this.player,
    required this.audio,
    required this.value,
  });

  static const _speeds = [1.0, 1.25, 1.5, 2.0];

  void _skip(int seconds) {
    var to = value.position + Duration(seconds: seconds);
    if (to < Duration.zero) to = Duration.zero;
    if (to > value.duration) to = value.duration;
    audio.seekTo(to);
  }

  @override
  Widget build(BuildContext context) {
    final config = player.config;
    final messages = config.messages.resolveFor(context);
    final artwork = player.artwork;
    final title = config.title;
    final subtitle = player.subtitle;
    final skip = config.visibility.skipDuration.inSeconds;
    final fraction = value.duration > Duration.zero
        ? value.position.inMilliseconds / value.duration.inMilliseconds
        : 0.0;
    const small = TextStyle(color: Colors.white70, fontSize: 11);

    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 14,
      children: [
        Container(
          width: 210,
          height: 210,
          decoration: BoxDecoration(
            color: const Color(0xFF39415A),
            borderRadius: BorderRadius.circular(24),
            image: artwork == null
                ? null
                : DecorationImage(image: artwork, fit: BoxFit.cover),
          ),
          child: artwork == null
              ? const PlayerGlyphIcon(
                  Icons.headphones_rounded,
                  color: Colors.white,
                  size: 64,
                )
              : null,
        ),
        Column(
          spacing: 2,
          children: [
            if (title != null)
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            if (subtitle != null) Text(subtitle, style: small),
          ],
        ),
        // Time runs left to right in every language, like the video bar.
        Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            spacing: 6,
            children: [
              _WaveSeekBar(
                fraction: fraction.clamp(0, 1),
                onSeek: (to) => audio.seekTo(value.duration * to),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(value.position.formatTime(), style: small),
                  Text(value.duration.formatTime(), style: small),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 18,
                children: [
                  PlayerBarButton(
                    size: 48,
                    tooltip: messages.skipBackwardText,
                    onTap: () => _skip(-skip),
                    child: const PlayerGlyphIcon(
                      Icons.replay_10_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  IconButton.filled(
                    tooltip: value.isPlaying
                        ? messages.pauseText
                        : messages.playText,
                    onPressed: value.isPlaying ? audio.pause : audio.play,
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: PlayerTokens.ink,
                      fixedSize: const Size(66, 66),
                    ),
                    icon: PlayerGlyphIcon(
                      value.isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      color: PlayerTokens.ink,
                      size: 30,
                    ),
                  ),
                  PlayerBarButton(
                    size: 48,
                    tooltip: messages.skipForwardText,
                    onTap: () => _skip(skip),
                    child: const PlayerGlyphIcon(
                      Icons.forward_10_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 8,
          children: [
            PlayerBarChip(
              label:
                  '${value.playbackSpeed.toString().replaceAll(RegExp(r'\.0$'), '')}x',
              tooltip: messages.playbackSpeedText,
              onTap: () => audio.setPlaybackSpeed(
                _speeds.firstWhere(
                  (speed) => speed > value.playbackSpeed,
                  orElse: () => _speeds.first,
                ),
              ),
            ),
            for (final button in PlayerCustomButtons.of(context))
              PlayerBarButton(
                tooltip: button.label,
                onTap: button.onTap,
                child: PlayerGlyphIcon(
                  button.icon,
                  color: Colors.white,
                  size: 20,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// A seek bar drawn as sound bars. The shape is decoration, not the sound.
class _WaveSeekBar extends StatelessWidget {
  final double fraction;
  final ValueChanged<double> onSeek;

  const _WaveSeekBar({required this.fraction, required this.onSeek});

  static const _heights = <double>[
    10, 18, 28, 16, 34, 44, 26, 38, 20, 30, 48, 24, 36, 18, //
    30, 42, 22, 34, 14, 28, 40, 20, 30, 12, 22, 16, 10,
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        void seek(Offset at) =>
            onSeek((at.dx / constraints.maxWidth).clamp(0.0, 1.0));
        return Semantics(
          slider: true,
          value: '${(fraction * 100).round()}%',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (details) => seek(details.localPosition),
            onHorizontalDragUpdate: (details) => seek(details.localPosition),
            child: SizedBox(
              height: 52,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var i = 0; i < _heights.length; i++)
                    Container(
                      width: 4,
                      height: _heights[i],
                      decoration: BoxDecoration(
                        color: i < fraction * _heights.length
                            ? PlayerTokens.accent
                            : Colors.white24,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
