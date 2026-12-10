import 'package:material_ui/material_ui.dart';

import '../../core/widgets/player_glyphs.dart';
import '../../core/widgets/player_tokens.dart';
import '../../youtube_player/models/youtube_player_config.dart';
import '../models/extra_options.dart';
import 'watch_overlays.dart';
import 'watch_session.dart';

/// The devices your casting library found.
class CastPicker extends StatelessWidget {
  final WatchSession session;
  final PlayerTextConfig messages;

  const CastPicker({super.key, required this.session, required this.messages});

  @override
  Widget build(BuildContext context) {
    final devices = session.config.cast?.devices ?? const <CastDevice>[];
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: session.closeCastPicker,
      child: ColoredBox(
        color: const Color(0x4D05080E),
        child: Align(
          alignment: AlignmentDirectional.topEnd,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 220),
                child: Material(
                  color: PlayerTokens.menu,
                  borderRadius: BorderRadius.circular(14),
                  clipBehavior: Clip.antiAlias,
                  child: ListView(
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    children: [
                      if (devices.isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(14),
                          child: Text(
                            messages.noDevicesText,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      for (final device in devices)
                        ListTile(
                          dense: true,
                          leading: const PlayerGlyphIcon(
                            Icons.tv_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                          title: Text(
                            device.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                          onTap: () => session.castTo(device),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shown here while the video plays on a TV.
class CastingScreen extends StatelessWidget {
  final WatchSession session;
  final PlayerTextConfig messages;

  const CastingScreen({
    super.key,
    required this.session,
    required this.messages,
  });

  @override
  Widget build(BuildContext context) {
    final cast = session.config.cast;
    final device = cast?.playingOn;
    if (cast == null || device == null) return const SizedBox.shrink();
    final seek = cast.onSeekBy;
    final playPause = cast.onPlayPause;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {},
      child: ColoredBox(
        color: const Color(0xFF0E1015),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 10,
                children: [
                  const PlayerGlyphIcon(
                    Icons.cast_connected_rounded,
                    color: Colors.white,
                    size: 34,
                  ),
                  Text(
                    messages.castingToText.replaceAll('{device}', device.name),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.none,
                    ),
                  ),
                  // A timeline keeps its direction in right-to-left layouts.
                  Row(
                    textDirection: TextDirection.ltr,
                    mainAxisSize: MainAxisSize.min,
                    spacing: 14,
                    children: [
                      if (seek != null)
                        PlayerBarButton(
                          size: 44,
                          tooltip: '-10',
                          onTap: () => seek(const Duration(seconds: -10)),
                          child: const PlayerGlyphIcon(
                            Icons.replay_10_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      if (playPause != null)
                        IconButton.filled(
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: PlayerTokens.ink,
                            fixedSize: const Size.square(52),
                          ),
                          onPressed: playPause,
                          icon: PlayerGlyphIcon(
                            cast.isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            color: PlayerTokens.ink,
                            size: 28,
                          ),
                        ),
                      if (seek != null)
                        PlayerBarButton(
                          size: 44,
                          tooltip: '+10',
                          onTap: () => seek(const Duration(seconds: 10)),
                          child: const PlayerGlyphIcon(
                            Icons.forward_10_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                    ],
                  ),
                  WatchButton(
                    label: messages.stopCastingText,
                    onPressed: cast.onStop,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
