import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/watch_options.dart';

/// The viewer's name over the video: one readable copy and one faint one.
class WatermarkLayer extends StatefulWidget {
  final VideoWatermark watermark;

  const WatermarkLayer({super.key, required this.watermark});

  @override
  State<WatermarkLayer> createState() => _WatermarkLayerState();
}

class _WatermarkLayerState extends State<WatermarkLayer> {
  static const _places = [
    Alignment(-0.8, -0.65),
    Alignment(0.75, -0.2),
    Alignment(-0.3, 0.35),
    Alignment(0.7, -0.7),
    Alignment(-0.75, 0.05),
  ];

  Timer? _timer;
  int _step = 0;

  @override
  void initState() {
    super.initState();
    _restart();
  }

  @override
  void didUpdateWidget(WatermarkLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.watermark.moving != widget.watermark.moving) _restart();
  }

  void _restart() {
    _timer?.cancel();
    _timer = widget.watermark.moving
        ? Timer.periodic(
            const Duration(seconds: 6),
            (_) => setState(() => _step++),
          )
        : null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final place = _places[_step % _places.length];
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          _Mark(text: widget.watermark.text, alignment: place, opacity: 0.38),
          _Mark(text: widget.watermark.text, alignment: -place, opacity: 0.14),
        ],
      ),
    );
  }
}

class _Mark extends StatelessWidget {
  final String text;
  final Alignment alignment;
  final double opacity;

  const _Mark({
    required this.text,
    required this.alignment,
    required this.opacity,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.clip,
        textDirection: TextDirection.ltr,
        style: TextStyle(
          color: Colors.white.withValues(alpha: opacity),
          fontSize: 13,
          fontWeight: FontWeight.w600,
          decoration: TextDecoration.none,
          shadows: [
            Shadow(
              color: Colors.black.withValues(alpha: opacity),
              blurRadius: 2,
            ),
          ],
        ),
      ),
    );
  }
}
