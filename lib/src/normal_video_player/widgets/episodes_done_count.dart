import 'package:material_ui/material_ui.dart';

import '../../youtube_player/models/player_text_config.dart';
import '../models/video_episode.dart';

/// "2 of 5 done" for a list of lessons. Shows nothing until one was watched.
class EpisodesDoneCount extends StatelessWidget {
  final List<VideoEpisode> episodes;
  final PlayerTextConfig messages;

  const EpisodesDoneCount({
    super.key,
    required this.episodes,
    required this.messages,
  });

  @override
  Widget build(BuildContext context) {
    if (!episodes.any((e) => e.watchedProgress > 0)) {
      return const SizedBox.shrink();
    }
    // The last seconds of a lesson are often skipped.
    final done = episodes.where((e) => e.watchedProgress >= 0.95).length;
    return Text(
      messages.completedCountText
          .replaceAll('{done}', '$done')
          .replaceAll('{total}', '${episodes.length}'),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(color: Colors.white70, fontSize: 12),
    );
  }
}
