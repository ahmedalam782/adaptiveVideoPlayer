import 'package:material_ui/material_ui.dart';

import '../core/widgets/player_glyphs.dart';
import '../core/widgets/player_tokens.dart';
import '../youtube_player/models/player_text_config.dart';
import 'feed_clip.dart';
import 'feed_models.dart';
import 'feed_widgets.dart';

/// A row of videos swiped sideways. The middle one runs silently; tapping a
/// side one brings it to the middle.
class AdaptiveVideoSlider<T> extends StatefulWidget {
  final List<T> videos;
  final ReelVideo Function(T item) video;

  /// A heading above the row.
  final String? title;

  /// The middle video was tapped: open your player.
  final void Function(T item)? onTap;

  final double height;
  final PlayerTextConfig text;

  const AdaptiveVideoSlider({
    super.key,
    required this.videos,
    required this.video,
    this.title,
    this.onTap,
    this.height = 330,
    this.text = const PlayerTextConfig(),
  });

  @override
  State<AdaptiveVideoSlider<T>> createState() => _AdaptiveVideoSliderState<T>();
}

class _AdaptiveVideoSliderState<T> extends State<AdaptiveVideoSlider<T>>
    with FeedVisibility<AdaptiveVideoSlider<T>> {
  PageController? _pages;
  double _fraction = 0.7;
  final FeedClipPool _pool = FeedClipPool();
  int _index = 0;
  bool _muted = true;
  bool _onScreen = false;

  @override
  void initState() {
    super.initState();
    _fill();
  }

  @override
  void didUpdateWidget(AdaptiveVideoSlider<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_index >= widget.videos.length) _index = 0;
    _fill();
  }

  @override
  void visibilityChecked(bool visible) {
    if (visible == _onScreen) return;
    _onScreen = visible;
    _apply();
  }

  @override
  void dispose() {
    _pool.dispose();
    _pages?.dispose();
    super.dispose();
  }

  /// Only the middle video is loaded; the others are posters.
  void _fill() {
    if (widget.videos.isEmpty) return;
    _pool.keep(
      _index,
      widget.videos.length,
      (i) => widget.video(widget.videos[i]),
      around: 0,
    );
    _apply();
  }

  void _apply() => _pool[_index]?.run(_onScreen, muted: _muted);

  /// A card is about 220 wide at most, whatever the screen.
  PageController _controllerFor(double width) {
    final fraction = (220 / width).clamp(0.2, 0.75);
    final old = _pages;
    if (old == null || (fraction - _fraction).abs() > 0.01) {
      _fraction = fraction;
      _pages = PageController(viewportFraction: fraction, initialPage: _index);
      if (old != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
      }
    }
    return _pages!;
  }

  @override
  Widget build(BuildContext context) {
    final messages = widget.text.resolveFor(context);
    final title = widget.title;
    return Directionality(
      textDirection: messages.resolveTextDirection(context),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          SizedBox(
            height: widget.height,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final pages = _controllerFor(constraints.maxWidth);
                return PageView.builder(
                  key: ObjectKey(pages),
                  controller: pages,
                  scrollBehavior: const FeedScrollBehavior(),
                  itemCount: widget.videos.length,
                  onPageChanged: (index) {
                    setState(() => _index = index);
                    _fill();
                  },
                  itemBuilder: (context, index) => _SliderCard(
                    clip: index == _index ? _pool[index] : null,
                    thumbnail: widget.video(widget.videos[index]).thumbnail,
                    current: index == _index,
                    muted: _muted,
                    messages: messages,
                    onMute: () {
                      setState(() => _muted = !_muted);
                      _apply();
                    },
                    onTap: index == _index
                        ? () => widget.onTap?.call(widget.videos[index])
                        : () => pages.animateToPage(
                            index,
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOut,
                          ),
                  ),
                );
              },
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 6,
            children: [
              for (var i = 0; i < widget.videos.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: i == _index ? 18 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: i == _index
                        ? PlayerTokens.accent
                        : const Color(0xFF4A5266),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SliderCard extends StatelessWidget {
  final FeedClip? clip;
  final ImageProvider? thumbnail;
  final bool current;
  final bool muted;
  final PlayerTextConfig messages;
  final VoidCallback onMute;
  final VoidCallback onTap;

  const _SliderCard({
    required this.clip,
    required this.thumbnail,
    required this.current,
    required this.muted,
    required this.messages,
    required this.onMute,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedPadding(
      duration: const Duration(milliseconds: 200),
      padding: EdgeInsets.symmetric(horizontal: 6, vertical: current ? 0 : 20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          fit: StackFit.expand,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: FeedClipView(
                clip: clip,
                thumbnail: thumbnail,
                messages: messages,
              ),
            ),
            if (!current)
              const IgnorePointer(child: Center(child: FeedPlayBadge(size: 40)))
            else
              PositionedDirectional(
                end: 8,
                bottom: 8,
                child: FeedRoundButton(
                  size: 36,
                  tooltip: muted
                      ? messages.unmuteAudioText
                      : messages.muteAudioText,
                  onTap: onMute,
                  child: PlayerGlyphIcon(
                    muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                    size: 18,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
