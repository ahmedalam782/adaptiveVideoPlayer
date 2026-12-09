// The player's own icon set: rounded 24x24 line glyphs that replace the
// Material icons as defaults. A developer's `PlayerIcon` override is never
// touched by this file.
import 'package:material_ui/material_ui.dart';

/// One glyph of the player icon family.
enum PlayerGlyph {
  play,
  pause,
  stop,
  replay,
  skipForward,
  next,
  previous,
  volume,
  volumeLow,
  mute,
  captions,
  settings,
  pip,
  fullscreen,
  exitFullscreen,
  back,
  forward,
  up,
  down,
  close,
  expand,
  check,
  add,
  remove,
  lock,
  unlock,
  episodes,
  alert,
  loop,
  speed,
  quality,
  eye,
  brightness,
  heart,
  heartFilled,
  comment,
  share,
  send,
  star,
  headphones,
}

/// Draws the player glyph that stands in for [icon], or the plain Material
/// icon when the family has no glyph for it. It is still an [Icon], so code
/// that looks icons up by their [IconData] keeps working.
class PlayerGlyphIcon extends Icon {
  const PlayerGlyphIcon(
    super.icon, {
    super.key,
    super.color,
    super.size,
    super.textDirection,
  });

  /// The fallback to ask for on a skip button that jumps by [duration].
  static IconData skipIcon(Duration duration, {required bool forward}) =>
      switch (duration.inSeconds) {
        5 => forward ? Icons.forward_5_rounded : Icons.replay_5_rounded,
        10 => forward ? Icons.forward_10_rounded : Icons.replay_10_rounded,
        30 => forward ? Icons.forward_30_rounded : Icons.replay_30_rounded,
        // No glyph carries other numbers, so show the arrow without one.
        _ => forward ? Icons.fast_forward_rounded : Icons.fast_rewind_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final glyph = _glyphs[icon];
    if (glyph == null) return super.build(context);

    final theme = IconTheme.of(context);
    final dimension = size ?? theme.size ?? 24.0;
    var paintColor = color ?? theme.color ?? Colors.white;
    final opacity = theme.opacity ?? 1.0;
    if (opacity != 1.0) {
      paintColor = paintColor.withValues(alpha: paintColor.a * opacity);
    }
    final mirror =
        (icon?.matchTextDirection ?? false) &&
        (glyph.$1 == PlayerGlyph.back || glyph.$1 == PlayerGlyph.forward) &&
        (textDirection ?? Directionality.maybeOf(context)) == TextDirection.rtl;

    return SizedBox.square(
      dimension: dimension,
      child: Center(
        child: CustomPaint(
          size: Size.square(dimension),
          painter: PlayerGlyphPainter(
            glyph: glyph.$1,
            color: paintColor,
            number: glyph.$2,
            mirror: mirror,
          ),
        ),
      ),
    );
  }
}

/// Paints one [PlayerGlyph] scaled from its 24x24 grid.
class PlayerGlyphPainter extends CustomPainter {
  final PlayerGlyph glyph;
  final Color color;
  final int? number;
  final bool mirror;

  const PlayerGlyphPainter({
    required this.glyph,
    required this.color,
    this.number,
    this.mirror = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.shortestSide / 24.0);
    if (mirror) {
      canvas.translate(24, 0);
      canvas.scale(-1, 1);
    }
    final stroke = _strokePath(glyph);
    if (stroke != null) {
      canvas.drawPath(
        stroke,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.7
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
    final fill = _fillPath(glyph);
    if (fill != null) canvas.drawPath(fill, Paint()..color = color);
    if (number != null) {
      final text = TextPainter(
        text: TextSpan(
          text: '$number',
          style: TextStyle(
            color: color,
            fontSize: 7.2,
            fontWeight: FontWeight.w700,
            height: 1,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final baseline = text.computeDistanceToActualBaseline(
        TextBaseline.alphabetic,
      );
      text.paint(canvas, Offset(12 - text.width / 2, 15.9 - baseline));
      text.dispose();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PlayerGlyphPainter old) =>
      old.glyph != glyph ||
      old.color != color ||
      old.number != number ||
      old.mirror != mirror;
}

// IconData overrides ==, so this cannot be a const map.
final Map<IconData, (PlayerGlyph, int?)> _glyphs = {
  Icons.play_arrow: (PlayerGlyph.play, null),
  Icons.play_arrow_rounded: (PlayerGlyph.play, null),
  Icons.play_arrow_outlined: (PlayerGlyph.play, null),
  Icons.pause: (PlayerGlyph.pause, null),
  Icons.pause_rounded: (PlayerGlyph.pause, null),
  Icons.stop_rounded: (PlayerGlyph.stop, null),
  Icons.replay: (PlayerGlyph.replay, null),
  Icons.replay_rounded: (PlayerGlyph.replay, null),
  Icons.refresh_rounded: (PlayerGlyph.replay, null),
  Icons.skip_next_rounded: (PlayerGlyph.next, null),
  Icons.skip_previous_rounded: (PlayerGlyph.previous, null),
  Icons.volume_up: (PlayerGlyph.volume, null),
  Icons.volume_up_rounded: (PlayerGlyph.volume, null),
  Icons.volume_down: (PlayerGlyph.volumeLow, null),
  Icons.volume_down_rounded: (PlayerGlyph.volumeLow, null),
  Icons.volume_off: (PlayerGlyph.mute, null),
  Icons.volume_off_rounded: (PlayerGlyph.mute, null),
  Icons.subtitles_outlined: (PlayerGlyph.captions, null),
  Icons.closed_caption: (PlayerGlyph.captions, null),
  Icons.closed_caption_outlined: (PlayerGlyph.captions, null),
  Icons.closed_caption_rounded: (PlayerGlyph.captions, null),
  Icons.settings: (PlayerGlyph.settings, null),
  Icons.settings_outlined: (PlayerGlyph.settings, null),
  Icons.picture_in_picture_alt_rounded: (PlayerGlyph.pip, null),
  Icons.fullscreen: (PlayerGlyph.fullscreen, null),
  Icons.fullscreen_rounded: (PlayerGlyph.fullscreen, null),
  Icons.fullscreen_exit: (PlayerGlyph.exitFullscreen, null),
  Icons.fullscreen_exit_rounded: (PlayerGlyph.exitFullscreen, null),
  Icons.arrow_back: (PlayerGlyph.back, null),
  Icons.arrow_back_rounded: (PlayerGlyph.back, null),
  Icons.arrow_forward_rounded: (PlayerGlyph.forward, null),
  Icons.chevron_right: (PlayerGlyph.forward, null),
  Icons.expand_more_rounded: (PlayerGlyph.down, null),
  Icons.close: (PlayerGlyph.close, null),
  Icons.close_rounded: (PlayerGlyph.close, null),
  Icons.open_in_full_rounded: (PlayerGlyph.expand, null),
  Icons.check_rounded: (PlayerGlyph.check, null),
  Icons.add_rounded: (PlayerGlyph.add, null),
  Icons.remove_rounded: (PlayerGlyph.remove, null),
  Icons.lock_outline_rounded: (PlayerGlyph.lock, null),
  Icons.lock_open_rounded: (PlayerGlyph.unlock, null),
  Icons.video_library_outlined: (PlayerGlyph.episodes, null),
  Icons.error_outline: (PlayerGlyph.alert, null),
  Icons.repeat_rounded: (PlayerGlyph.loop, null),
  Icons.loop: (PlayerGlyph.loop, null),
  Icons.speed_rounded: (PlayerGlyph.speed, null),
  Icons.hd: (PlayerGlyph.quality, null),
  Icons.high_quality: (PlayerGlyph.quality, null),
  Icons.remove_red_eye_outlined: (PlayerGlyph.eye, null),
  Icons.wb_sunny_rounded: (PlayerGlyph.brightness, null),
  Icons.favorite_border_rounded: (PlayerGlyph.heart, null),
  Icons.favorite_rounded: (PlayerGlyph.heartFilled, null),
  Icons.mode_comment_outlined: (PlayerGlyph.comment, null),
  Icons.share_rounded: (PlayerGlyph.share, null),
  Icons.send_rounded: (PlayerGlyph.send, null),
  Icons.headphones_rounded: (PlayerGlyph.headphones, null),
  Icons.star_rounded: (PlayerGlyph.star, null),
  Icons.star_border_rounded: (PlayerGlyph.star, null),
  Icons.replay_5_rounded: (PlayerGlyph.replay, 5),
  Icons.forward_5_rounded: (PlayerGlyph.skipForward, 5),
  Icons.replay_10_rounded: (PlayerGlyph.replay, 10),
  Icons.forward_10_rounded: (PlayerGlyph.skipForward, 10),
  Icons.replay_30_rounded: (PlayerGlyph.replay, 30),
  Icons.forward_30_rounded: (PlayerGlyph.skipForward, 30),
};

Path? _strokePath(PlayerGlyph glyph) => switch (glyph) {
  PlayerGlyph.replay =>
    Path()
      ..moveTo(4.6, 9.9)
      ..arcToPoint(
        const Offset(12, 5),
        radius: const Radius.circular(8),
        largeArc: true,
        clockwise: false,
      )
      ..lineTo(9.6, 5)
      ..moveTo(11.8, 2.4)
      ..lineTo(9.2, 5)
      ..lineTo(11.8, 7.6),
  PlayerGlyph.skipForward =>
    Path()
      ..moveTo(19.4, 9.9)
      ..arcToPoint(
        const Offset(12, 5),
        radius: const Radius.circular(8),
        largeArc: true,
      )
      ..lineTo(14.4, 5)
      ..moveTo(12.2, 2.4)
      ..lineTo(14.8, 5)
      ..lineTo(12.2, 7.6),
  PlayerGlyph.volume =>
    Path()
      ..moveTo(11.2, 5.6)
      ..lineTo(7.2, 9)
      ..lineTo(5, 9)
      ..arcToPoint(
        const Offset(3.5, 10.5),
        radius: const Radius.circular(1.5),
        clockwise: false,
      )
      ..lineTo(3.5, 13.5)
      ..arcToPoint(
        const Offset(5, 15),
        radius: const Radius.circular(1.5),
        clockwise: false,
      )
      ..lineTo(7.2, 15)
      ..lineTo(11.2, 18.4)
      ..cubicTo(11.85, 18.95, 12.85, 18.49, 12.85, 17.64)
      ..lineTo(12.85, 6.36)
      ..cubicTo(12.85, 5.51, 11.85, 5.05, 11.2, 5.6)
      ..close()
      ..moveTo(16, 9.4)
      ..arcToPoint(const Offset(16, 14.6), radius: const Radius.circular(3.8))
      ..moveTo(18.4, 7)
      ..arcToPoint(const Offset(18.4, 17), radius: const Radius.circular(7.2)),
  PlayerGlyph.volumeLow =>
    Path()
      ..moveTo(11.2, 5.6)
      ..lineTo(7.2, 9)
      ..lineTo(5, 9)
      ..arcToPoint(
        const Offset(3.5, 10.5),
        radius: const Radius.circular(1.5),
        clockwise: false,
      )
      ..lineTo(3.5, 13.5)
      ..arcToPoint(
        const Offset(5, 15),
        radius: const Radius.circular(1.5),
        clockwise: false,
      )
      ..lineTo(7.2, 15)
      ..lineTo(11.2, 18.4)
      ..cubicTo(11.85, 18.95, 12.85, 18.49, 12.85, 17.64)
      ..lineTo(12.85, 6.36)
      ..cubicTo(12.85, 5.51, 11.85, 5.05, 11.2, 5.6)
      ..close()
      ..moveTo(16, 9.4)
      ..arcToPoint(const Offset(16, 14.6), radius: const Radius.circular(3.8)),
  PlayerGlyph.mute =>
    Path()
      ..moveTo(11.2, 5.6)
      ..lineTo(7.2, 9)
      ..lineTo(5, 9)
      ..arcToPoint(
        const Offset(3.5, 10.5),
        radius: const Radius.circular(1.5),
        clockwise: false,
      )
      ..lineTo(3.5, 13.5)
      ..arcToPoint(
        const Offset(5, 15),
        radius: const Radius.circular(1.5),
        clockwise: false,
      )
      ..lineTo(7.2, 15)
      ..lineTo(11.2, 18.4)
      ..cubicTo(11.85, 18.95, 12.85, 18.49, 12.85, 17.64)
      ..lineTo(12.85, 6.36)
      ..cubicTo(12.85, 5.51, 11.85, 5.05, 11.2, 5.6)
      ..close()
      ..moveTo(16.2, 9.8)
      ..lineTo(20.6, 14.2)
      ..moveTo(20.6, 9.8)
      ..lineTo(16.2, 14.2),
  PlayerGlyph.captions =>
    Path()
      ..addRRect(RRect.fromLTRBR(3, 5, 21, 19, const Radius.circular(4)))
      ..moveTo(10.4, 10.5)
      ..arcToPoint(
        const Offset(10.4, 13.5),
        radius: const Radius.circular(2.1),
        largeArc: true,
        clockwise: false,
      )
      ..moveTo(17, 10.5)
      ..arcToPoint(
        const Offset(17, 13.5),
        radius: const Radius.circular(2.1),
        largeArc: true,
        clockwise: false,
      ),
  PlayerGlyph.settings =>
    Path()
      ..moveTo(4, 7.5)
      ..lineTo(12.5, 7.5)
      ..moveTo(17.5, 7.5)
      ..lineTo(20, 7.5)
      ..moveTo(4, 16.5)
      ..lineTo(6.5, 16.5)
      ..moveTo(11.5, 16.5)
      ..lineTo(20, 16.5)
      ..addOval(Rect.fromCircle(center: const Offset(15, 7.5), radius: 2.4))
      ..addOval(Rect.fromCircle(center: const Offset(9, 16.5), radius: 2.4)),
  PlayerGlyph.pip =>
    Path()
      ..moveTo(10, 19)
      ..lineTo(6.5, 19)
      ..arcToPoint(const Offset(3, 15.5), radius: const Radius.circular(3.5))
      ..lineTo(3, 8.5)
      ..arcToPoint(const Offset(6.5, 5), radius: const Radius.circular(3.5))
      ..lineTo(17.5, 5)
      ..arcToPoint(const Offset(21, 8.5), radius: const Radius.circular(3.5))
      ..lineTo(21, 9.5),
  PlayerGlyph.fullscreen =>
    Path()
      ..moveTo(4, 9)
      ..lineTo(4, 7.5)
      ..arcToPoint(const Offset(7.5, 4), radius: const Radius.circular(3.5))
      ..lineTo(9, 4)
      ..moveTo(15, 4)
      ..lineTo(16.5, 4)
      ..arcToPoint(const Offset(20, 7.5), radius: const Radius.circular(3.5))
      ..lineTo(20, 9)
      ..moveTo(20, 15)
      ..lineTo(20, 16.5)
      ..arcToPoint(const Offset(16.5, 20), radius: const Radius.circular(3.5))
      ..lineTo(15, 20)
      ..moveTo(9, 20)
      ..lineTo(7.5, 20)
      ..arcToPoint(const Offset(4, 16.5), radius: const Radius.circular(3.5))
      ..lineTo(4, 15),
  PlayerGlyph.exitFullscreen =>
    Path()
      ..moveTo(9, 4)
      ..lineTo(9, 5.5)
      ..arcToPoint(const Offset(5.5, 9), radius: const Radius.circular(3.5))
      ..lineTo(4, 9)
      ..moveTo(15, 4)
      ..lineTo(15, 5.5)
      ..arcToPoint(
        const Offset(18.5, 9),
        radius: const Radius.circular(3.5),
        clockwise: false,
      )
      ..lineTo(20, 9)
      ..moveTo(20, 15)
      ..lineTo(18.5, 15)
      ..arcToPoint(
        const Offset(15, 18.5),
        radius: const Radius.circular(3.5),
        clockwise: false,
      )
      ..lineTo(15, 20)
      ..moveTo(4, 15)
      ..lineTo(5.5, 15)
      ..arcToPoint(const Offset(9, 18.5), radius: const Radius.circular(3.5))
      ..lineTo(9, 20),
  PlayerGlyph.back =>
    Path()
      ..moveTo(14.5, 6)
      ..lineTo(8.5, 12)
      ..lineTo(14.5, 18),
  PlayerGlyph.forward =>
    Path()
      ..moveTo(9.5, 6)
      ..lineTo(15.5, 12)
      ..lineTo(9.5, 18),
  PlayerGlyph.up =>
    Path()
      ..moveTo(6.5, 14.5)
      ..lineTo(12, 9)
      ..lineTo(17.5, 14.5),
  PlayerGlyph.down =>
    Path()
      ..moveTo(6.5, 9.5)
      ..lineTo(12, 15)
      ..lineTo(17.5, 9.5),
  PlayerGlyph.close =>
    Path()
      ..moveTo(7, 7)
      ..lineTo(17, 17)
      ..moveTo(17, 7)
      ..lineTo(7, 17),
  PlayerGlyph.expand =>
    Path()
      ..moveTo(14, 5)
      ..lineTo(19, 5)
      ..lineTo(19, 10)
      ..moveTo(19, 5)
      ..lineTo(13, 11)
      ..moveTo(10, 19)
      ..lineTo(5, 19)
      ..lineTo(5, 14)
      ..moveTo(5, 19)
      ..lineTo(11, 13),
  PlayerGlyph.check =>
    Path()
      ..moveTo(5, 12.5)
      ..lineTo(9.5, 17)
      ..lineTo(19, 7.5),
  PlayerGlyph.add =>
    Path()
      ..moveTo(12, 6)
      ..lineTo(12, 18)
      ..moveTo(6, 12)
      ..lineTo(18, 12),
  PlayerGlyph.remove =>
    Path()
      ..moveTo(6, 12)
      ..lineTo(18, 12),
  PlayerGlyph.lock =>
    Path()
      ..addRRect(RRect.fromLTRBR(5, 10.5, 19, 20.5, const Radius.circular(3.5)))
      ..moveTo(8, 10.5)
      ..lineTo(8, 8)
      ..arcToPoint(const Offset(16, 8), radius: const Radius.circular(4))
      ..lineTo(16, 10.5)
      ..moveTo(12, 14.5)
      ..lineTo(12, 16.5),
  PlayerGlyph.unlock =>
    Path()
      ..addRRect(RRect.fromLTRBR(5, 10.5, 19, 20.5, const Radius.circular(3.5)))
      ..moveTo(8, 10.5)
      ..lineTo(8, 8)
      ..arcToPoint(const Offset(15.7, 6.5), radius: const Radius.circular(4))
      ..moveTo(12, 14.5)
      ..lineTo(12, 16.5),
  PlayerGlyph.episodes =>
    Path()
      ..moveTo(9.5, 7)
      ..lineTo(20, 7)
      ..moveTo(9.5, 12)
      ..lineTo(20, 12)
      ..moveTo(9.5, 17)
      ..lineTo(20, 17),
  PlayerGlyph.alert =>
    Path()
      ..moveTo(10.3, 4.6)
      ..lineTo(3.2, 17)
      ..arcToPoint(
        const Offset(4.9, 20),
        radius: const Radius.circular(2),
        clockwise: false,
      )
      ..lineTo(19.1, 20)
      ..arcToPoint(
        const Offset(20.8, 17),
        radius: const Radius.circular(2),
        clockwise: false,
      )
      ..lineTo(13.7, 4.6)
      ..arcToPoint(
        const Offset(10.3, 4.6),
        radius: const Radius.circular(2),
        clockwise: false,
      )
      ..close()
      ..moveTo(12, 9.5)
      ..lineTo(12, 13.5),
  PlayerGlyph.loop =>
    Path()
      ..moveTo(6, 8)
      ..lineTo(16, 8)
      ..arcToPoint(const Offset(19, 11), radius: const Radius.circular(3))
      ..lineTo(19, 12)
      ..moveTo(18, 16)
      ..lineTo(8, 16)
      ..arcToPoint(const Offset(5, 13), radius: const Radius.circular(3))
      ..lineTo(5, 12)
      ..moveTo(8.5, 5.5)
      ..lineTo(6, 8)
      ..lineTo(8.5, 10.5)
      ..moveTo(15.5, 13.5)
      ..lineTo(18, 16)
      ..lineTo(15.5, 18.5),
  PlayerGlyph.speed =>
    Path()
      ..moveTo(5.7, 18.5)
      ..arcToPoint(
        const Offset(18.3, 18.5),
        radius: const Radius.circular(8.5),
        largeArc: true,
      )
      ..moveTo(12, 13)
      ..lineTo(15.5, 9.2),
  PlayerGlyph.quality =>
    Path()
      ..addRRect(RRect.fromLTRBR(3, 5, 21, 19, const Radius.circular(4)))
      ..moveTo(7.2, 9.5)
      ..lineTo(7.2, 14.5)
      ..moveTo(10.8, 9.5)
      ..lineTo(10.8, 14.5)
      ..moveTo(7.2, 12)
      ..lineTo(10.8, 12)
      ..moveTo(13.6, 9.5)
      ..lineTo(13.6, 14.5)
      ..lineTo(14.5, 14.5)
      ..arcToPoint(
        const Offset(14.5, 9.5),
        radius: const Radius.circular(2.5),
        clockwise: false,
      )
      ..close(),
  PlayerGlyph.eye =>
    Path()
      ..moveTo(3, 12)
      ..cubicTo(5.2, 7.8, 8.4, 6, 12, 6)
      ..cubicTo(15.6, 6, 18.8, 7.8, 21, 12)
      ..cubicTo(18.8, 16.2, 15.6, 18, 12, 18)
      ..cubicTo(8.4, 18, 5.2, 16.2, 3, 12)
      ..close()
      ..addOval(Rect.fromCircle(center: const Offset(12, 12), radius: 2.8)),
  PlayerGlyph.brightness =>
    Path()
      ..addOval(Rect.fromCircle(center: const Offset(12, 12), radius: 4))
      ..moveTo(12, 2.8)
      ..lineTo(12, 5.2)
      ..moveTo(12, 18.8)
      ..lineTo(12, 21.2)
      ..moveTo(2.8, 12)
      ..lineTo(5.2, 12)
      ..moveTo(18.8, 12)
      ..lineTo(21.2, 12)
      ..moveTo(5.5, 5.5)
      ..lineTo(7.2, 7.2)
      ..moveTo(16.8, 16.8)
      ..lineTo(18.5, 18.5)
      ..moveTo(18.5, 5.5)
      ..lineTo(16.8, 7.2)
      ..moveTo(7.2, 16.8)
      ..lineTo(5.5, 18.5),
  PlayerGlyph.heart || PlayerGlyph.heartFilled =>
    Path()
      ..moveTo(12, 19.5)
      ..cubicTo(12, 19.5, 4.5, 15.2, 4.5, 9.6)
      ..arcToPoint(const Offset(12, 7.3), radius: const Radius.circular(4.1))
      ..arcToPoint(const Offset(19.5, 9.6), radius: const Radius.circular(4.1))
      ..cubicTo(19.5, 15.2, 12, 19.5, 12, 19.5)
      ..close(),
  PlayerGlyph.comment =>
    Path()
      ..moveTo(20, 11.5)
      ..arcToPoint(const Offset(9, 18.1), radius: const Radius.circular(7.5))
      ..lineTo(4.5, 19.5)
      ..lineTo(5.8, 15.3)
      ..arcToPoint(
        const Offset(20, 11.5),
        radius: const Radius.circular(7.5),
        largeArc: true,
      )
      ..close(),
  PlayerGlyph.share =>
    Path()
      ..moveTo(13, 5.5)
      ..lineTo(20, 12)
      ..lineTo(13, 18.5)
      ..lineTo(13, 15)
      ..cubicTo(8, 15, 5.5, 16.5, 4, 19)
      ..cubicTo(4, 13, 7.5, 9.5, 13, 9)
      ..close(),
  PlayerGlyph.send =>
    Path()
      ..moveTo(20, 4)
      ..lineTo(3.8, 10.2)
      ..lineTo(10.5, 13.5)
      ..lineTo(13.8, 20.2)
      ..close()
      ..moveTo(10.5, 13.5)
      ..lineTo(20, 4),
  PlayerGlyph.star =>
    Path()
      ..moveTo(12, 4)
      ..lineTo(14.5, 9)
      ..lineTo(20, 9.8)
      ..lineTo(16, 13.7)
      ..lineTo(16.9, 19.2)
      ..lineTo(12, 16.6)
      ..lineTo(7.1, 19.2)
      ..lineTo(8, 13.7)
      ..lineTo(4, 9.8)
      ..lineTo(9.5, 9)
      ..close(),
  PlayerGlyph.headphones =>
    Path()
      ..moveTo(4.5, 15)
      ..lineTo(4.5, 12.5)
      ..arcToPoint(const Offset(19.5, 12.5), radius: const Radius.circular(7.5))
      ..lineTo(19.5, 15)
      ..addRRect(RRect.fromLTRBR(4, 14, 8, 20, const Radius.circular(1.8)))
      ..addRRect(RRect.fromLTRBR(16, 14, 20, 20, const Radius.circular(1.8))),
  _ => null,
};

Path? _fillPath(PlayerGlyph glyph) => switch (glyph) {
  PlayerGlyph.play =>
    Path()
      ..moveTo(8, 5.8)
      ..cubicTo(8, 4.55, 9.37, 3.78, 10.44, 4.43)
      ..lineTo(19.54, 10.15)
      ..arcToPoint(
        const Offset(19.54, 13.35),
        radius: const Radius.circular(1.9),
      )
      ..lineTo(10.44, 19.07)
      ..cubicTo(9.37, 19.72, 8, 18.95, 8, 17.7)
      ..close(),
  PlayerGlyph.pause =>
    Path()
      ..addRRect(
        RRect.fromLTRBR(6.4, 4.8, 10.4, 19.2, const Radius.circular(1.6)),
      )
      ..addRRect(
        RRect.fromLTRBR(13.6, 4.8, 17.6, 19.2, const Radius.circular(1.6)),
      ),
  PlayerGlyph.stop =>
    Path()..addRRect(
      RRect.fromLTRBR(5.5, 5.5, 18.5, 18.5, const Radius.circular(3)),
    ),
  PlayerGlyph.next =>
    Path()
      ..moveTo(5, 6.7)
      ..cubicTo(5, 5.6, 6.23, 4.94, 7.15, 5.56)
      ..lineTo(15.05, 10.86)
      ..arcToPoint(
        const Offset(15.05, 13.14),
        radius: const Radius.circular(1.37),
      )
      ..lineTo(7.15, 18.44)
      ..cubicTo(6.23, 19.06, 5, 18.4, 5, 17.3)
      ..close()
      ..addRRect(
        RRect.fromLTRBR(16.8, 5.2, 19.2, 18.8, const Radius.circular(1.2)),
      ),
  PlayerGlyph.previous =>
    Path()
      ..moveTo(19, 6.7)
      ..cubicTo(19, 5.6, 17.77, 4.94, 16.85, 5.56)
      ..lineTo(8.95, 10.86)
      ..arcToPoint(
        const Offset(8.95, 13.14),
        radius: const Radius.circular(1.37),
        clockwise: false,
      )
      ..lineTo(16.85, 18.44)
      ..cubicTo(17.77, 19.06, 19, 18.4, 19, 17.3)
      ..close()
      ..addRRect(
        RRect.fromLTRBR(4.8, 5.2, 7.2, 18.8, const Radius.circular(1.2)),
      ),
  PlayerGlyph.pip =>
    Path()
      ..addRRect(RRect.fromLTRBR(12, 12, 21.5, 19.5, const Radius.circular(2))),
  PlayerGlyph.episodes =>
    Path()
      ..addOval(Rect.fromCircle(center: const Offset(4.8, 7), radius: 1.3))
      ..addOval(Rect.fromCircle(center: const Offset(4.8, 12), radius: 1.3))
      ..addOval(Rect.fromCircle(center: const Offset(4.8, 17), radius: 1.3)),
  PlayerGlyph.alert =>
    Path()..addOval(Rect.fromCircle(center: const Offset(12, 16.6), radius: 1)),
  PlayerGlyph.speed =>
    Path()..addOval(Rect.fromCircle(center: const Offset(12, 13), radius: 1.6)),
  PlayerGlyph.heartFilled =>
    Path()
      ..moveTo(12, 19.5)
      ..cubicTo(12, 19.5, 4.5, 15.2, 4.5, 9.6)
      ..arcToPoint(const Offset(12, 7.3), radius: const Radius.circular(4.1))
      ..arcToPoint(const Offset(19.5, 9.6), radius: const Radius.circular(4.1))
      ..cubicTo(19.5, 15.2, 12, 19.5, 12, 19.5)
      ..close(),
  _ => null,
};
