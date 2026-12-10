import 'package:material_ui/material_ui.dart';

import '../../youtube_player/models/youtube_player_config.dart';
import '../models/watch_options.dart';
import '../utils/fullscreen_utils_export.dart';
import '../utils/video_player_web_safe.dart';
import 'normal_mini_player_bar.dart';
import 'normal_mini_player_content.dart';

/// Floating draggable Picture-in-Picture (Mini-Player) overlay for NormalVideoPlayer.
class NormalMiniPlayerOverlay extends StatefulWidget {
  final VideoPlayerController controller;

  /// Null once there is no page left to go back to.
  final VoidCallback? onExpand;
  final VoidCallback onClose;
  final PlayerTextConfig? messages;
  final PlayerStyleConfig? styling;
  final bool mirrorTimeline;
  final VideoWatermark? watermark;

  /// Shown on the phone bar. The title is the lesson, the subtitle the course.
  final String? title;
  final String? subtitle;

  const NormalMiniPlayerOverlay({
    super.key,
    required this.controller,
    this.onExpand,
    required this.onClose,
    this.messages,
    this.styling,
    this.mirrorTimeline = false,
    this.watermark,
    this.title,
    this.subtitle,
  });

  @override
  State<NormalMiniPlayerOverlay> createState() =>
      _NormalMiniPlayerOverlayState();
}

class _NormalMiniPlayerOverlayState extends State<NormalMiniPlayerOverlay> {
  Offset _offset = Offset.zero;
  final bool _controlsVisible = true;

  void _onDragDelta(Offset delta, bool isOsPipWindow) {
    if (isOsPipWindow) {
      moveDesktopPipWindow(delta.dx.round(), delta.dy.round());
    } else {
      setState(() {
        _offset += delta;
      });
    }
  }

  void _seekBy(int seconds) {
    final value = widget.controller.value;
    var target = value.position + Duration(seconds: seconds);
    if (target.isNegative) target = Duration.zero;
    if (value.duration > Duration.zero && target > value.duration) {
      target = value.duration;
    }
    widget.controller.seekTo(target);
  }

  @override
  Widget build(BuildContext context) {
    final textDirection =
        widget.messages?.resolveTextDirection(context) ??
        Directionality.maybeOf(context) ??
        TextDirection.ltr;
    final isRtl = textDirection == TextDirection.rtl;
    final isOsPipWindow = isDesktopPipMode();

    if (isOsPipWindow) {
      return Directionality(
        textDirection: textDirection,
        child: Scaffold(
          backgroundColor: Colors.black,
          body: SizedBox.expand(
            child: NormalMiniPlayerContent(
              watermark: widget.watermark,
              controller: widget.controller,
              isOsPipWindow: true,
              mirrorTimeline: widget.mirrorTimeline,
              messages: widget.messages,
              controlsVisible: _controlsVisible,
              onClose: widget.onClose,
              onExpand: widget.onExpand,
              onSeekBy: _seekBy,
              onDragDelta: (delta) => _onDragDelta(delta, true),
            ),
          ),
        ),
      );
    }

    final phone = (MediaQuery.maybeSizeOf(context)?.width ?? 360) < 600;
    final headline = widget.title ?? '';
    if (phone && headline.isNotEmpty) {
      return Directionality(
        textDirection: textDirection,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              left: 10,
              right: 10,
              bottom: 10 + MediaQuery.paddingOf(context).bottom,
              child: NormalMiniPlayerBar(
                controller: widget.controller,
                title: headline,
                subtitle: widget.subtitle,
                messages: widget.messages,
                onClose: widget.onClose,
                onExpand: widget.onExpand,
              ),
            ),
          ],
        ),
      );
    }

    return Directionality(
      textDirection: textDirection,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            left: isRtl ? (16 + _offset.dx) : null,
            right: isRtl ? null : (16 - _offset.dx),
            bottom: 24 - _offset.dy,
            child: NormalMiniPlayerContent(
              watermark: widget.watermark,
              controller: widget.controller,
              isOsPipWindow: false,
              mirrorTimeline: widget.mirrorTimeline,
              messages: widget.messages,
              controlsVisible: _controlsVisible,
              onClose: widget.onClose,
              onExpand: widget.onExpand,
              onSeekBy: _seekBy,
              onDragDelta: (delta) => _onDragDelta(delta, false),
            ),
          ),
        ],
      ),
    );
  }
}
