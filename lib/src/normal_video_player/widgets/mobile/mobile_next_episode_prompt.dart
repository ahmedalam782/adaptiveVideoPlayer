import 'package:material_ui/material_ui.dart';
import '../../../core/widgets/player_glyphs.dart';
import '../../../core/widgets/player_tokens.dart';

/// Phone end-of-episode actions: next episode and watch credits.
class MobileNextEpisodePrompt extends StatelessWidget {
  final String nextLabel;
  final String creditsLabel;
  final VoidCallback onNext;
  final VoidCallback onWatchCredits;

  const MobileNextEpisodePrompt({
    super.key,
    required this.nextLabel,
    required this.creditsLabel,
    required this.onNext,
    required this.onWatchCredits,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: PlayerTokens.ink,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: onNext,
            icon: const PlayerGlyphIcon(Icons.play_arrow_rounded),
            label: Text(
              nextLabel,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: PlayerTokens.glass,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: onWatchCredits,
            child: Text(creditsLabel),
          ),
        ],
      ),
    );
  }
}
