import 'package:material_ui/material_ui.dart';

import '../core/extensions/player_duration_extensions.dart';
import '../core/widgets/player_glyphs.dart';
import '../core/widgets/player_tokens.dart';
import '../youtube_player/models/player_text_config.dart';
import 'feed_clip.dart';
import 'feed_models.dart';
import 'feed_widgets.dart';

/// A video card for a list: either a poster with its length, or a silent video
/// that runs while the card is on screen.
class AdaptiveVideoPreview extends StatefulWidget {
  final ReelVideo video;

  /// Runs silently while at least half of the card is on screen. Otherwise only
  /// the poster, a play sign and [duration] show.
  final bool autoPlayMuted;

  /// Shown on the poster.
  final Duration? duration;

  /// Opens the full player.
  final VoidCallback? onTap;

  final double aspectRatio;
  final BorderRadius borderRadius;
  final PlayerTextConfig text;

  const AdaptiveVideoPreview({
    super.key,
    required this.video,
    this.autoPlayMuted = false,
    this.duration,
    this.onTap,
    this.aspectRatio = 16 / 9,
    this.borderRadius = const BorderRadius.all(Radius.circular(14)),
    this.text = const PlayerTextConfig(),
  });

  @override
  State<AdaptiveVideoPreview> createState() => _AdaptiveVideoPreviewState();
}

class _AdaptiveVideoPreviewState extends State<AdaptiveVideoPreview>
    with FeedVisibility<AdaptiveVideoPreview> {
  FeedClip? _clip;
  bool _muted = true;

  @override
  void didUpdateWidget(AdaptiveVideoPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.video.url != widget.video.url ||
        oldWidget.autoPlayMuted != widget.autoPlayMuted) {
      _release();
    }
  }

  @override
  void dispose() {
    _clip?.dispose();
    super.dispose();
  }

  @override
  void visibilityChecked(bool visible) {
    if (!widget.autoPlayMuted) return;
    if (!visible) return _release();
    if (_clip == null) {
      setState(() => _clip = FeedClip(widget.video));
      _clip!.run(true, muted: _muted);
    }
  }

  /// Off screen the video is let go, so a long list stays light.
  void _release() {
    final clip = _clip;
    if (clip == null) return;
    setState(() => _clip = null);
    WidgetsBinding.instance.addPostFrameCallback((_) => clip.dispose());
  }

  @override
  Widget build(BuildContext context) {
    final messages = widget.text.resolveFor(context);
    final clip = _clip;
    final duration = widget.duration;
    return AspectRatio(
      aspectRatio: widget.aspectRatio,
      child: ClipRRect(
        borderRadius: widget.borderRadius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: widget.onTap,
              child: FeedClipView(
                clip: clip,
                thumbnail: widget.video.thumbnail,
                messages: messages,
              ),
            ),
            if (!widget.autoPlayMuted)
              const IgnorePointer(
                child: Center(child: FeedPlayBadge(size: 48)),
              ),
            if (clip != null) ...[
              PositionedDirectional(
                end: 8,
                bottom: 10,
                child: FeedRoundButton(
                  size: 36,
                  tooltip: _muted
                      ? messages.unmuteAudioText
                      : messages.muteAudioText,
                  onTap: () {
                    setState(() => _muted = !_muted);
                    clip.run(true, muted: _muted);
                  },
                  child: PlayerGlyphIcon(
                    _muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                    size: 18,
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: FeedProgressLine(clip: clip),
              ),
            ] else if (duration != null)
              PositionedDirectional(
                start: 8,
                bottom: 8,
                child: IgnorePointer(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: PlayerTokens.glass,
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Text(
                      duration.formatTime(),
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
