import 'package:material_ui/material_ui.dart';

import '../../core/widgets/player_glyphs.dart';
import '../../core/widgets/player_live_tag.dart';

/// Live badge and viewer count indicator for YouTube player.
class YouTubeLiveBadge extends StatelessWidget {
  final bool isLive;
  final String? viewerCount;
  final String liveText;
  final Color? badgeColor;
  final Color? iconColor;
  final Color? textColor;

  const YouTubeLiveBadge({
    super.key,
    this.isLive = false,
    this.viewerCount,
    this.liveText = 'LIVE',
    this.badgeColor,
    this.iconColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    if (!isLive && viewerCount == null) return const SizedBox.shrink();

    final effectiveBadgeColor = badgeColor ?? Colors.red;
    final effectiveIconColor = iconColor ?? Colors.white;
    final effectiveTextColor = textColor ?? Colors.white;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isLive) PlayerLiveTag(text: liveText, color: effectiveBadgeColor),
        if (viewerCount != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                PlayerGlyphIcon(
                  Icons.person,
                  color: effectiveIconColor,
                  size: 14,
                ),
                const SizedBox(width: 6),
                Text(
                  viewerCount!,
                  style: TextStyle(
                    color: effectiveTextColor,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
