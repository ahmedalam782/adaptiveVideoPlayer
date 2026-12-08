import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../core/widgets/player_glyphs.dart';
import '../core/widgets/player_tokens.dart';
import '../normal_video_player/utils/video_player_web_safe.dart';
import '../normal_video_player/watch/watch_overlays.dart';
import '../normal_video_player/widgets/adaptive_video_surface.dart';
import '../youtube_player/models/player_text_config.dart';
import 'feed_clip.dart';

/// The picture of a [FeedClip]: the thumbnail while it loads, the video, or the
/// error with a retry button. A tall video fills the box, a wide one fits it.
class FeedClipView extends StatelessWidget {
  final FeedClip? clip;
  final ImageProvider? thumbnail;
  final PlayerTextConfig messages;

  const FeedClipView({
    super.key,
    required this.clip,
    required this.messages,
    this.thumbnail,
  });

  @override
  Widget build(BuildContext context) {
    final clip = this.clip;
    final thumbnail = clip?.video.thumbnail ?? this.thumbnail;
    final still = ColoredBox(
      color: const Color(0xFF0E1015),
      child: thumbnail == null
          ? const SizedBox.expand()
          : Image(
              image: thumbnail,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (_, _, _) => const SizedBox.expand(),
            ),
    );
    if (clip == null) return still;

    return ListenableBuilder(
      listenable: clip,
      builder: (context, _) {
        if (clip.failed) {
          return ColoredBox(
            color: const Color(0xFF0E1015),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 10,
                children: [
                  Text(
                    messages.videoLoadFailedText,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  WatchButton(
                    label: messages.retryText,
                    solid: true,
                    onPressed: clip.retry,
                  ),
                ],
              ),
            ),
          );
        }
        final controller = clip.controller;
        if (controller == null) {
          return Stack(
            fit: StackFit.expand,
            children: [
              still,
              const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ],
          );
        }
        final size = controller.value.size;
        final width = size.width > 0 ? size.width : 9.0;
        final height = size.height > 0 ? size.height : 16.0;
        return ColoredBox(
          color: Colors.black,
          child: FittedBox(
            fit: width > height ? BoxFit.contain : BoxFit.cover,
            clipBehavior: Clip.hardEdge,
            child: SizedBox(
              width: width,
              height: height,
              // On the web the video element takes the tap for itself, so the
              // feed around it would never get it.
              child: IgnorePointer(
                child: VideoPlayer(
                  controller,
                  key: AdaptiveVideoSurface.keyForController(controller),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A round glass button over a video.
class FeedRoundButton extends StatelessWidget {
  final Widget child;
  final String tooltip;
  final VoidCallback onTap;
  final double size;
  final Color? background;
  final double? radius;

  const FeedRoundButton({
    super.key,
    required this.child,
    required this.tooltip,
    required this.onTap,
    this.size = 46,
    this.background,
    this.radius,
  });

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius ?? size / 2),
    );
    return Tooltip(
      message: tooltip,
      child: Material(
        color: background ?? PlayerTokens.glass,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: SizedBox(
            width: size,
            height: size,
            child: Center(
              child: IconTheme.merge(
                data: const IconThemeData(color: Colors.white, size: 22),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A white circle with a play sign.
class FeedPlayBadge extends StatelessWidget {
  final double size;

  const FeedPlayBadge({super.key, this.size = 60});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: PlayerGlyphIcon(
          Icons.play_arrow_rounded,
          color: PlayerTokens.ink,
          size: size * 0.45,
        ),
      ),
    );
  }
}

/// The darkening behind text at the top and bottom of a tall video.
class FeedShade extends StatelessWidget {
  const FeedShade({super.key});

  @override
  Widget build(BuildContext context) {
    return const IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              PlayerTokens.scrimTop,
              Colors.transparent,
              Colors.transparent,
              PlayerTokens.scrimBottom,
            ],
            stops: [0, 0.28, 0.66, 1],
          ),
        ),
        child: SizedBox.expand(),
      ),
    );
  }
}

/// The poster of a channel: a picture, or the first letter of the name.
class FeedAvatar extends StatelessWidget {
  final ImageProvider? image;
  final String name;
  final double size;

  const FeedAvatar({
    super.key,
    required this.image,
    required this.name,
    this.size = 34,
  });

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: const Color(0xFF39415A),
      foregroundImage: image,
      child: Text(
        name.isEmpty ? '' : name.characters.first,
        style: TextStyle(color: Colors.white, fontSize: size * 0.4),
      ),
    );
  }
}

/// Lets a mouse drag a feed too, on the web and desktop.
class FeedScrollBehavior extends MaterialScrollBehavior {
  const FeedScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => PointerDeviceKind.values.toSet();
}

/// A thin line showing how far a clip is.
class FeedProgressLine extends StatelessWidget {
  final FeedClip clip;

  const FeedProgressLine({super.key, required this.clip});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: clip,
      builder: (context, _) {
        final controller = clip.controller;
        if (controller == null) return const SizedBox(height: 3);
        return ValueListenableBuilder<VideoPlayerValue>(
          valueListenable: controller,
          builder: (context, value, _) => LinearProgressIndicator(
            minHeight: 3,
            borderRadius: BorderRadius.circular(3),
            color: PlayerTokens.accent,
            backgroundColor: Colors.white30,
            value: value.duration > Duration.zero
                ? value.position.inMilliseconds / value.duration.inMilliseconds
                : 0,
          ),
        );
      },
    );
  }
}

/// Tells a card inside a list whether at least half of it is on screen, so it
/// does not play where nobody looks.
mixin FeedVisibility<W extends StatefulWidget> on State<W> {
  ScrollPosition? _scroll;
  bool _checking = false;

  /// Called after a layout that may have moved the card.
  void visibilityChecked(bool visible);

  /// Looks again once the next frame is laid out.
  void checkVisibility() {
    if (_checking) return;
    _checking = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checking = false;
      if (mounted) visibilityChecked(_halfShown);
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  bool get _halfShown {
    if (!TickerMode.valuesOf(context).enabled) return false;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize || !box.attached) return false;
    final card = box.localToGlobal(Offset.zero) & box.size;
    var view = Offset.zero & MediaQuery.sizeOf(context);
    final list = Scrollable.maybeOf(context)?.context.findRenderObject();
    if (list is RenderBox && list.hasSize) {
      view = view.intersect(list.localToGlobal(Offset.zero) & list.size);
    }
    final shown = card.intersect(view);
    if (shown.width <= 0 || shown.height <= 0) return false;
    return shown.width * shown.height >= card.width * card.height / 2;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scroll?.removeListener(checkVisibility);
    _scroll = Scrollable.maybeOf(context)?.position;
    _scroll?.addListener(checkVisibility);
    checkVisibility();
  }

  @override
  void didUpdateWidget(W oldWidget) {
    super.didUpdateWidget(oldWidget);
    checkVisibility();
  }

  @override
  void dispose() {
    _scroll?.removeListener(checkVisibility);
    super.dispose();
  }
}
