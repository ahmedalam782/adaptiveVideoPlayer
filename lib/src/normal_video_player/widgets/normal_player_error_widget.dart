import 'package:material_ui/material_ui.dart';

import '../../core/constants/player_strings.dart';
import '../../youtube_player/models/youtube_player_config.dart';
import '../../core/widgets/player_glyphs.dart';
import '../../core/widgets/player_tokens.dart';

/// Error display widget for normal video player.
class NormalPlayerErrorWidget extends StatelessWidget {
  final String errorMessage;
  final PlayerStyleConfig? styling;
  final Widget Function(BuildContext context, String errorMessage)?
  customBuilder;
  final VoidCallback? onRetry;
  final String retryText;

  const NormalPlayerErrorWidget({
    super.key,
    required this.errorMessage,
    this.styling,
    this.customBuilder,
    this.onRetry,
    this.retryText = PlayerStrings.retry,
  });

  @override
  Widget build(BuildContext context) {
    if (customBuilder != null) {
      return customBuilder!(context, errorMessage);
    }

    return Container(
      decoration: BoxDecoration(
        color: styling?.backgroundColor ?? Colors.black,
        borderRadius: BorderRadius.circular(8),
      ),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                PlayerIcon.resolve(
                  context,
                  icon: styling?.icons.errorIcon,
                  fallbackIcon: Icons.error_outline,
                  defaultColor: styling?.errorIconColor ?? Colors.white,
                  defaultSize: 40,
                ),
                const SizedBox(height: 8),
                Text(
                  errorMessage,
                  style: TextStyle(
                    color: styling?.textColor ?? Colors.white,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                if (onRetry != null) ...[
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: onRetry,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: PlayerTokens.ink,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const PlayerGlyphIcon(
                      Icons.refresh_rounded,
                      size: 16,
                      color: PlayerTokens.ink,
                    ),
                    label: Text(
                      retryText,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
