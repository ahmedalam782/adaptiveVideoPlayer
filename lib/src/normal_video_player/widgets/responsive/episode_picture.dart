import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/player_glyphs.dart';
import '../../models/video_episode.dart';

/// The picture of an episode: its `thumbnailUrl` (a link or an `assets/` path),
/// or a designed block with the episode number when there is none or it fails.
///
/// To show one banner or logo on every episode, send the same `thumbnailUrl`.
class EpisodePicture extends StatelessWidget {
  const EpisodePicture({super.key, required this.episode, this.dimmed = false});

  final VideoEpisode episode;

  /// A darker block, for the episode that is playing.
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final url = episode.thumbnailUrl;
    final fallback = _Placeholder(number: episode.number, dimmed: dimmed);
    if (url == null || url.isEmpty) return fallback;
    final image = url.startsWith('assets/')
        ? Image.asset(
            url,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => fallback,
          )
        : Image.network(
            url,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => fallback,
            loadingBuilder: (_, child, progress) =>
                progress == null ? child : fallback,
          );
    return SizedBox.expand(child: image);
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.number, required this.dimmed});

  final int? number;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dimmed
              ? const [Color(0xFF3B3F4A), Color(0xFF23262E)]
              : const [Color(0xFF2B2F38), Color(0xFF1A1C22)],
        ),
      ),
      child: Center(
        child: number == null
            ? const PlayerGlyphIcon(
                Icons.movie_creation_outlined,
                color: Colors.white38,
                size: 28,
              )
            : Text(
                '$number',
                style: const TextStyle(
                  color: Colors.white38,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
  }
}
