import 'package:material_ui/material_ui.dart';

import '../../core/widgets/player_tokens.dart';
import '../models/video_config.dart';
import 'watch_scope.dart';

/// Your own buttons on a control bar. Takes no room when there are none.
class PlayerCustomButtons extends StatelessWidget {
  final Color color;

  const PlayerCustomButtons({super.key, this.color = Colors.white});

  /// The buttons of the player around [context]: casting and downloading when
  /// configured, then your own.
  static List<PlayerButton> of(BuildContext context) {
    final session = WatchScope.maybeOf(context);
    if (session == null) return const [];
    final config = session.config;
    final download = config.download;
    final messages = config.messages.resolveFor(context);
    return [
      if (config.cast != null)
        PlayerButton(
          icon: session.casting
              ? Icons.cast_connected_rounded
              : Icons.cast_rounded,
          label: messages.castText,
          onTap: session.openCastPicker,
        ),
      if (download != null && download.isSupported)
        switch (download.status) {
          DownloadStatus.running => PlayerButton(
            icon: Icons.downloading_rounded,
            label: messages.downloadingText.replaceAll(
              '{percent}',
              '${(download.progress * 100).floor()}',
            ),
            onTap: download.cancel,
          ),
          DownloadStatus.done => PlayerButton(
            icon: Icons.download_done_rounded,
            label: messages.downloadedText,
            onTap: () {},
          ),
          _ => PlayerButton(
            icon: Icons.download_rounded,
            label: download.status == DownloadStatus.failed
                ? messages.downloadFailedText
                : messages.downloadText,
            onTap: download.start,
          ),
        },
      ...?config.buttons,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final buttons = of(context);
    if (buttons.isEmpty) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final button in buttons)
          PlayerBarButton(
            size: 32,
            tooltip: button.label,
            onTap: button.onTap,
            child: Icon(button.icon, color: color, size: 20),
          ),
      ],
    );
  }
}
