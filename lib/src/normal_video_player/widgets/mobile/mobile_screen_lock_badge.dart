import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/player_glyphs.dart';
import '../../../core/widgets/player_tokens.dart';
import '../../../youtube_player/models/player_text_config.dart';

/// Phone lock confirmation. Shown only while the screen is locked.
class MobileScreenLockBadge extends StatelessWidget {
  final bool isRtl;
  final VoidCallback onUnlock;
  final VoidCallback? onDismiss;
  final PlayerTextConfig? messages;

  const MobileScreenLockBadge({
    super.key,
    required this.isRtl,
    required this.onUnlock,
    this.onDismiss,
    this.messages,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onDismiss,
      child: Center(
        child: GestureDetector(
          onTap: onUnlock,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: PlayerTokens.glass,
                  shape: BoxShape.circle,
                  border: Border.all(color: PlayerTokens.glassBorder),
                ),
                child: const PlayerGlyphIcon(
                  Icons.lock_outline_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                PlayerTextConfig.orBuiltIn(
                  messages,
                  rtl: isRtl,
                ).screenLockedText,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                PlayerTextConfig.orBuiltIn(
                  messages,
                  rtl: isRtl,
                ).tapToUnlockText,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
