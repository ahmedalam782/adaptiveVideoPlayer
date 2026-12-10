import 'package:material_ui/material_ui.dart';

import '../../core/widgets/player_glyphs.dart';
import '../../core/widgets/player_tokens.dart';

/// End-of-episode actions. It sits in the bottom corner at the end of the
/// reading direction, with "next episode" on the outer edge.
///
/// With a [countdown], a grey fill crosses the "next" button and
/// [onCountdownEnd] is called when it reaches the other side.
class NextEpisodePrompt extends StatefulWidget {
  final String nextLabel;
  final String creditsLabel;
  final VoidCallback onNext;
  final VoidCallback onWatchCredits;
  final TextDirection textDirection;

  /// Smaller buttons for a short phone player.
  final bool compact;

  /// How long the fill takes. `null` draws a plain button.
  final Duration? countdown;

  /// Whether the fill is moving, as it does while the video plays.
  final bool running;

  /// Where the fill starts, from 0 to 1, so it carries on where it was.
  final double progress;
  final ValueChanged<double>? onProgress;
  final VoidCallback? onCountdownEnd;

  const NextEpisodePrompt({
    super.key,
    required this.nextLabel,
    required this.creditsLabel,
    required this.onNext,
    required this.onWatchCredits,
    required this.textDirection,
    this.compact = false,
    this.countdown,
    this.running = false,
    this.progress = 0,
    this.onProgress,
    this.onCountdownEnd,
  });

  static double heightFor({required bool compact}) => compact ? 30 : 40;

  @override
  State<NextEpisodePrompt> createState() => _NextEpisodePromptState();
}

class _NextEpisodePromptState extends State<NextEpisodePrompt>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fill =
      AnimationController(
          vsync: this,
          value: widget.progress,
          // "Reduce motion" must not shorten the time the viewer has.
          animationBehavior: AnimationBehavior.preserve,
        )
        ..addListener(() => widget.onProgress?.call(_fill.value))
        ..addStatusListener((status) {
          if (status == AnimationStatus.completed) {
            widget.onCountdownEnd?.call();
          }
        });

  @override
  void initState() {
    super.initState();
    _run();
  }

  @override
  void didUpdateWidget(NextEpisodePrompt oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.running != widget.running ||
        oldWidget.countdown != widget.countdown) {
      _run();
    }
  }

  void _run() {
    final time = widget.countdown;
    if (time == null || time <= Duration.zero || !widget.running) {
      _fill.stop();
      return;
    }
    _fill.duration = time;
    if (_fill.value < 1) _fill.forward();
  }

  @override
  void dispose() {
    _fill.dispose();
    super.dispose();
  }

  ButtonStyle _style(
    Color background,
    Color foreground,
  ) => FilledButton.styleFrom(
    backgroundColor: background,
    foregroundColor: foreground,
    padding: EdgeInsets.symmetric(horizontal: widget.compact ? 10 : 16),
    minimumSize: Size(0, NextEpisodePrompt.heightFor(compact: widget.compact)),
    maximumSize: Size(
      double.infinity,
      NextEpisodePrompt.heightFor(compact: widget.compact),
    ),
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    visualDensity: VisualDensity.standard,
    textStyle: TextStyle(
      fontSize: widget.compact ? 12 : 14,
      fontWeight: FontWeight.w700,
    ),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(_radius)),
  );

  double get _radius => widget.compact ? 8 : 12;

  @override
  Widget build(BuildContext context) {
    final counting = widget.countdown != null;
    final next = FilledButton.icon(
      style: _style(
        counting ? Colors.transparent : Colors.white,
        PlayerTokens.ink,
      ),
      onPressed: widget.onNext,
      icon: PlayerGlyphIcon(
        Icons.play_arrow_rounded,
        size: widget.compact ? 16 : 20,
      ),
      label: Text(widget.nextLabel),
    );
    return Directionality(
      textDirection: widget.textDirection,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FilledButton(
            style: _style(PlayerTokens.glass, Colors.white),
            onPressed: widget.onWatchCredits,
            child: Text(widget.creditsLabel),
          ),
          const SizedBox(width: 8),
          if (!counting)
            next
          else
            ClipRRect(
              borderRadius: BorderRadius.circular(_radius),
              child: Stack(
                children: [
                  const Positioned.fill(child: ColoredBox(color: Colors.white)),
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: _fill,
                      builder: (context, _) => FractionallySizedBox(
                        alignment: AlignmentDirectional.centerStart,
                        widthFactor: _fill.value,
                        child: const ColoredBox(color: Color(0xFFBFC5D0)),
                      ),
                    ),
                  ),
                  next,
                ],
              ),
            ),
        ],
      ),
    );
  }
}
