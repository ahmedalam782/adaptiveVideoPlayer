import 'package:material_ui/material_ui.dart';
import '../../core/widgets/player_glyphs.dart';
import '../../core/widgets/player_tokens.dart';

/// End-of-episode actions. It sits in the bottom corner at the end of the
/// reading direction, with "next episode" on the outer edge.
class NextEpisodePrompt extends StatelessWidget {
  final String nextLabel;
  final String creditsLabel;
  final VoidCallback onNext;
  final VoidCallback onWatchCredits;
  final TextDirection textDirection;

  /// Smaller buttons for a short phone player.
  final bool compact;

  const NextEpisodePrompt({
    super.key,
    required this.nextLabel,
    required this.creditsLabel,
    required this.onNext,
    required this.onWatchCredits,
    required this.textDirection,
    this.compact = false,
  });

  static double heightFor({required bool compact}) => compact ? 30 : 40;

  ButtonStyle _style(Color background, Color foreground) =>
      FilledButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 16),
        minimumSize: Size(0, heightFor(compact: compact)),
        maximumSize: Size(double.infinity, heightFor(compact: compact)),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.standard,
        textStyle: TextStyle(
          fontSize: compact ? 12 : 14,
          fontWeight: FontWeight.w700,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(compact ? 8 : 12),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: textDirection,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FilledButton(
            style: _style(PlayerTokens.glass, Colors.white),
            onPressed: onWatchCredits,
            child: Text(creditsLabel),
          ),
          const SizedBox(width: 8),
          FilledButton.icon(
            style: _style(Colors.white, PlayerTokens.ink),
            onPressed: onNext,
            icon: PlayerGlyphIcon(
              Icons.play_arrow_rounded,
              size: compact ? 16 : 20,
            ),
            label: Text(nextLabel),
          ),
        ],
      ),
    );
  }
}
