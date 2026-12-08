import 'dart:async';

import 'package:adaptive_video_player/adaptive_video_player.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Starts every case with no sound, for automated runs:
/// `--dart-define=EXAMPLE_MUTED=true`.
const bool _muted = bool.fromEnvironment('EXAMPLE_MUTED');

/// What a case needs from the page to build its [VideoConfig].
class CaseKit {
  /// The player's texts and direction for the app language.
  final PlayerTextConfig text;

  /// Shows an event or callback under the player.
  final void Function(String event, [Map<String, dynamic>? data]) log;

  const CaseKit({required this.text, required this.log});
}

/// One case: a player, what is sent to it, and what it calls back.
class CasePage extends StatefulWidget {
  final String title;

  /// One or two lines saying what this case sends and what to try.
  final String note;

  /// Builds the whole config for this case. Nothing is shared between cases.
  final VideoConfig Function(CaseKit kit) config;

  /// Change this to start a new player.
  final Object playerKey;

  /// Switches and chips shown under the player.
  final List<Widget> controls;

  /// The language of the app, used for the player's texts.
  final PlayerTextConfig text;

  const CasePage({
    super.key,
    required this.title,
    required this.note,
    required this.config,
    required this.text,
    this.playerKey = 'player',
    this.controls = const [],
  });

  @override
  State<CasePage> createState() => _CasePageState();
}

class _CasePageState extends State<CasePage> {
  final ValueNotifier<List<String>> _events = ValueNotifier(const []);

  /// Keeps the same player when the page switches to its PiP layout.
  final GlobalKey _player = GlobalKey();
  bool _disposed = false;

  @override
  void initState() {
    super.initState();
    NativePipService.isInPip.addListener(_onPipChanged);
  }

  @override
  void dispose() {
    _disposed = true;
    NativePipService.setPipEnabled(false);
    NativePipService.isInPip.removeListener(_onPipChanged);
    _events.dispose();
    super.dispose();
  }

  void _onPipChanged() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  void _log(String event, [Map<String, dynamic>? data]) {
    // Some events arrive while the player is building, so add them after.
    scheduleMicrotask(() {
      if (_disposed) return;
      final line = data == null || data.isEmpty ? event : '$event  $data';
      _events.value = [line, ..._events.value.take(19)];
    });
  }

  VideoConfig _config() {
    final config = widget.config(CaseKit(text: widget.text, log: _log));
    if (!_muted) return config;
    final player = config.playerConfig;
    return config.copyWith(
      playerConfig: player.copyWith(
        playback: player.playback.copyWith(mute: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Desktop and Android PiP shrink this window, so only the video should
    // remain. iOS draws PiP in a separate system player.
    if (NativePipService.isInPip.value &&
        !kIsWeb &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: SizedBox.expand(
          child: _CasePlayer(
            key: _player,
            videoKey: widget.playerKey,
            config: _config(),
          ),
        ),
      );
    }

    final theme = Theme.of(context);
    final screen = MediaQuery.sizeOf(context);
    final isPhone = screen.shortestSide < 600;
    final width = isPhone ? screen.width : (screen.width - 32).clamp(0, 1100);
    final cap = (screen.height * 0.64).clamp(1.0, double.infinity);
    final floor = cap < 220 ? cap : 220.0;
    final height = (width * 9 / 16).clamp(floor, cap).toDouble();

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1132),
          child: ListView(
            padding: EdgeInsets.only(bottom: 32, top: isPhone ? 0 : 12),
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: isPhone ? 0 : 16),
                child: SizedBox(
                  height: height,
                  child: _CasePlayer(
                    key: _player,
                    videoKey: widget.playerKey,
                    config: _config(),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.note, style: theme.textTheme.bodyMedium),
                    if (widget.controls.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: widget.controls,
                      ),
                    ],
                    const SizedBox(height: 16),
                    ValueListenableBuilder<List<String>>(
                      valueListenable: _events,
                      builder: (context, events, _) => Directionality(
                        textDirection: TextDirection.ltr,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            events.isEmpty
                                ? (Localizations.localeOf(
                                            context,
                                          ).languageCode ==
                                          'ar'
                                      ? 'هنا بتظهر الأحداث اللي المشغل بيبعتها.'
                                      : 'Events from the player appear here.')
                                : events.join('\n'),
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12,
                              height: 1.6,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CasePlayer extends StatelessWidget {
  final Object? videoKey;
  final VideoConfig config;

  const _CasePlayer({super.key, required this.videoKey, required this.config});

  @override
  Widget build(BuildContext context) {
    return AdaptiveVideoPlayer(key: ValueKey(videoKey), config: config);
  }
}
