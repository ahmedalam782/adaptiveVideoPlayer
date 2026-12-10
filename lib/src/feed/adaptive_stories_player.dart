import 'package:material_ui/material_ui.dart';

import '../core/widgets/player_glyphs.dart';
import '../core/widgets/player_tokens.dart';
import '../normal_video_player/utils/video_player_web_safe.dart';
import '../youtube_player/models/player_text_config.dart';
import 'feed_clip.dart';
import 'feed_models.dart';
import 'feed_widgets.dart';
import 'reel_overlay.dart';

/// Stories: one video after another, with a bar for each at the top.
///
/// A tap on the reading end goes on, a tap on the start goes back, and holding
/// pauses. Replies and taps are handed to you.
class AdaptiveStoriesPlayer<T> extends StatefulWidget {
  final List<T> stories;
  final ReelVideo Function(T item) video;
  final ReelChannel? Function(T item)? channel;

  /// Round buttons beside the reply field, such as like and share.
  final List<ReelAction> Function(T item)? actions;

  /// Sends a reply. There is no text field without it.
  final void Function(T item, String reply)? onReply;

  /// The close button shows only with it.
  final VoidCallback? onClose;

  /// Runs after the last story.
  final VoidCallback? onFinished;

  /// Runs when the viewer leaves a story, with how far they watched it.
  final void Function(T item, Duration watched)? onView;

  final int initialIndex;

  /// Starts without sound.
  final bool startMuted;
  final PlayerTextConfig text;

  const AdaptiveStoriesPlayer({
    super.key,
    required this.stories,
    required this.video,
    this.channel,
    this.actions,
    this.onReply,
    this.onClose,
    this.onFinished,
    this.onView,
    this.initialIndex = 0,
    this.startMuted = false,
    this.text = const PlayerTextConfig(),
  });

  @override
  State<AdaptiveStoriesPlayer<T>> createState() =>
      _AdaptiveStoriesPlayerState<T>();
}

class _AdaptiveStoriesPlayerState<T> extends State<AdaptiveStoriesPlayer<T>>
    with WidgetsBindingObserver {
  final FeedClipPool _pool = FeedClipPool();
  final _reply = TextEditingController();
  final _replyFocus = FocusNode();

  late int _index = widget.initialIndex.clamp(0, widget.stories.length - 1);
  bool _paused = false;
  bool _held = false;
  late bool _muted = widget.startMuted;
  bool _appActive = true;
  bool _onScreen = true;
  bool _finished = false;
  VideoPlayerController? _followed;
  Duration _watched = Duration.zero;

  /// How far the current story is, from 0 to 1.
  final ValueNotifier<double> _progress = ValueNotifier(0);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // The story waits while the viewer writes.
    _replyFocus.addListener(_apply);
    _fill();
  }

  @override
  void didUpdateWidget(AdaptiveStoriesPlayer<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    _index = _index.clamp(0, widget.stories.length - 1);
    _fill();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final onScreen = TickerMode.valuesOf(context).enabled;
    if (onScreen != _onScreen) {
      _onScreen = onScreen;
      _apply();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appActive = state == AppLifecycleState.resumed;
    _apply();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _reportView();
    _followed?.removeListener(_follow);
    _pool.dispose();
    _reply.dispose();
    _replyFocus.dispose();
    _progress.dispose();
    super.dispose();
  }

  void _fill() {
    if (widget.stories.isEmpty) return;
    _pool.keep(
      _index,
      widget.stories.length,
      (i) => widget.video(widget.stories[i]),
      loop: false,
    );
    final clip = _pool[_index]!;
    clip.removeListener(_apply);
    clip.addListener(_apply);
    _apply();
  }

  void _apply() {
    final running =
        !_paused && !_held && !_replyFocus.hasFocus && _appActive && _onScreen;
    for (var i = _index - 1; i <= _index + 1; i++) {
      _pool[i]?.run(i == _index && running, muted: _muted);
    }
    final video = _pool[_index]?.controller;
    if (video != _followed) {
      _followed?.removeListener(_follow);
      _followed = video?..addListener(_follow);
    }
  }

  void _follow() {
    final value = _followed?.value;
    if (value == null || value.duration <= Duration.zero) return;
    if (value.position > _watched) _watched = value.position;
    _progress.value =
        value.position.inMilliseconds / value.duration.inMilliseconds;
    if (value.position >= value.duration) _go(_index + 1);
  }

  void _reportView() {
    if (_watched > Duration.zero && _index < widget.stories.length) {
      widget.onView?.call(widget.stories[_index], _watched);
    }
    _watched = Duration.zero;
  }

  void _go(int index) {
    if (index >= widget.stories.length) {
      if (!_finished) {
        _finished = true;
        widget.onFinished?.call();
      }
      return;
    }
    _finished = false;
    _followed?.removeListener(_follow);
    _followed = null;
    if (index < 0 || index == _index) {
      _pool[_index]?.rewind();
      _progress.value = 0;
      _apply();
      return;
    }
    _reportView();
    _pool[_index]?.rewind();
    _progress.value = 0;
    setState(() {
      _index = index;
      _paused = false;
    });
    _fill();
  }

  void _hold(bool held) {
    _held = held;
    _apply();
  }

  void _send() {
    final text = _reply.text.trim();
    if (text.isEmpty) return;
    widget.onReply!(widget.stories[_index], text);
    _reply.clear();
    _replyFocus.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.stories.isEmpty) return const SizedBox.shrink();
    final messages = widget.text.resolveFor(context);
    final direction = messages.resolveTextDirection(context);
    final item = widget.stories[_index];
    final channel = widget.channel?.call(item);
    final actions = widget.actions?.call(item) ?? const <ReelAction>[];

    return Directionality(
      textDirection: direction,
      child: Material(
        color: const Color(0xFF0E1015),
        child: Stack(
          fit: StackFit.expand,
          children: [
            LayoutBuilder(
              builder: (context, constraints) => GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (details) {
                  if (_replyFocus.hasFocus) return _replyFocus.unfocus();
                  final left =
                      details.localPosition.dx < constraints.maxWidth / 3;
                  final back = direction == TextDirection.rtl
                      ? details.localPosition.dx > constraints.maxWidth * 2 / 3
                      : left;
                  _go(back ? _index - 1 : _index + 1);
                },
                onLongPressStart: (_) => _hold(true),
                onLongPressEnd: (_) => _hold(false),
                child: FeedClipView(
                  clip: _pool[_index],
                  thumbnail: widget.video(item).thumbnail,
                  messages: messages,
                ),
              ),
            ),
            const FeedShade(),
            PositionedDirectional(
              top: 0,
              start: 10,
              end: 10,
              child: SafeArea(
                bottom: false,
                child: Column(
                  spacing: 8,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: _StoryBars(
                        count: widget.stories.length,
                        current: _index,
                        progress: _progress,
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: ReelInfo(channel: channel, messages: messages),
                        ),
                        FeedRoundButton(
                          size: 36,
                          background: Colors.transparent,
                          tooltip: _paused
                              ? messages.playText
                              : messages.pauseText,
                          onTap: () {
                            setState(() => _paused = !_paused);
                            _apply();
                          },
                          child: PlayerGlyphIcon(
                            _paused
                                ? Icons.play_arrow_rounded
                                : Icons.pause_rounded,
                          ),
                        ),
                        FeedRoundButton(
                          size: 36,
                          background: Colors.transparent,
                          tooltip: _muted
                              ? messages.unmuteAudioText
                              : messages.muteAudioText,
                          onTap: () {
                            setState(() => _muted = !_muted);
                            _apply();
                          },
                          child: PlayerGlyphIcon(
                            _muted
                                ? Icons.volume_off_rounded
                                : Icons.volume_up_rounded,
                          ),
                        ),
                        if (widget.onClose != null)
                          FeedRoundButton(
                            size: 36,
                            background: Colors.transparent,
                            tooltip: messages.closeText,
                            onTap: widget.onClose!,
                            child: const PlayerGlyphIcon(Icons.close_rounded),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            PositionedDirectional(
              start: 10,
              end: 10,
              bottom: 14,
              child: SafeArea(
                top: false,
                child: Row(
                  spacing: 8,
                  children: [
                    Expanded(
                      child: widget.onReply == null
                          ? const SizedBox.shrink()
                          : TextField(
                              controller: _reply,
                              focusNode: _replyFocus,
                              onSubmitted: (_) => _send(),
                              textInputAction: TextInputAction.send,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                              ),
                              decoration: InputDecoration(
                                isDense: true,
                                hintText: messages.replyStoryText,
                                hintStyle: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                                filled: true,
                                fillColor: PlayerTokens.glass,
                                border: OutlineInputBorder(
                                  borderSide: BorderSide.none,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                    ),
                    for (final action in actions)
                      ReelActionRail(actions: [action], messages: messages),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One thin bar for each story: full, filling or empty.
class _StoryBars extends StatelessWidget {
  final int count;
  final int current;
  final ValueNotifier<double> progress;

  const _StoryBars({
    required this.count,
    required this.current,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<double>(
      valueListenable: progress,
      builder: (context, filled, _) => Row(
        spacing: 4,
        children: [
          for (var i = 0; i < count; i++)
            Expanded(
              child: LinearProgressIndicator(
                minHeight: 3,
                borderRadius: BorderRadius.circular(3),
                color: Colors.white,
                backgroundColor: Colors.white38,
                value: i < current
                    ? 1
                    : i == current
                    ? filled.clamp(0, 1)
                    : 0,
              ),
            ),
        ],
      ),
    );
  }
}
