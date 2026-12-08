import 'package:material_ui/material_ui.dart';

import '../../core/widgets/player_tokens.dart';
import '../../youtube_player/models/player_text_config.dart';
import 'video_download.dart';

/// The videos a viewer can keep: each with its state, to start, stop, play or
/// delete it.
class AdaptiveDownloadList extends StatelessWidget {
  final List<VideoDownload> downloads;

  /// A saved video was tapped: open your player with `download.path`.
  final void Function(VideoDownload download)? onPlay;

  final PlayerTextConfig text;

  const AdaptiveDownloadList({
    super.key,
    required this.downloads,
    this.onPlay,
    this.text = const PlayerTextConfig(),
  });

  @override
  Widget build(BuildContext context) {
    final messages = text.resolveFor(context);
    return Directionality(
      textDirection: messages.resolveTextDirection(context),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          for (final download in downloads)
            ListenableBuilder(
              listenable: download,
              builder: (context, _) => _DownloadRow(
                download: download,
                messages: messages,
                onPlay: onPlay,
              ),
            ),
        ],
      ),
    );
  }
}

class _DownloadRow extends StatelessWidget {
  final VideoDownload download;
  final PlayerTextConfig messages;
  final void Function(VideoDownload download)? onPlay;

  const _DownloadRow({
    required this.download,
    required this.messages,
    required this.onPlay,
  });

  @override
  Widget build(BuildContext context) {
    final status = download.status;
    final state = switch (status) {
      DownloadStatus.running => messages.downloadingText.replaceAll(
        '{percent}',
        '${(download.progress * 100).floor()}',
      ),
      DownloadStatus.done => messages.downloadedText,
      DownloadStatus.failed => messages.downloadFailedText,
      DownloadStatus.idle => null,
    };
    final done = status == DownloadStatus.done;
    return Material(
      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.07),
      borderRadius: BorderRadius.circular(12),
      child: ListTile(
        onTap: done && onPlay != null ? () => onPlay!(download) : null,
        leading: done
            ? const Icon(Icons.check_circle_rounded, color: PlayerTokens.accent)
            : const Icon(Icons.movie_outlined),
        title: Text(
          download.title ?? download.url.split('/').last,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: state == null ? null : Text(state),
        trailing: switch (status) {
          DownloadStatus.running => IconButton(
            tooltip: messages.closeText,
            onPressed: download.cancel,
            icon: SizedBox.square(
              dimension: 24,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    strokeWidth: 2.5,
                    value: download.progress > 0 ? download.progress : null,
                  ),
                  const Icon(Icons.close_rounded, size: 14),
                ],
              ),
            ),
          ),
          DownloadStatus.done => IconButton(
            tooltip: messages.removeDownloadText,
            onPressed: download.remove,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
          _ => IconButton(
            tooltip: messages.downloadText,
            onPressed: download.isSupported ? download.start : null,
            icon: const Icon(Icons.download_rounded),
          ),
        },
      ),
    );
  }
}
