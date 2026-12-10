import 'package:material_ui/material_ui.dart';

import '../../normal_video_player/widgets/normal_mini_player_placeholder.dart';

/// Restore button placeholder UI shown in desktop views when player is docked in PiP mode.
class YouTubeDesktopPipPlaceholder extends StatelessWidget {
  final VoidCallback onRestore;
  final String restorePlayerText;

  const YouTubeDesktopPipPlaceholder({
    super.key,
    required this.onRestore,
    required this.restorePlayerText,
  });

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        onRestore();
      },
      child: NormalMiniPlayerPlaceholder(
        restoreText: restorePlayerText,
        onRestore: onRestore,
      ),
    );
  }
}
