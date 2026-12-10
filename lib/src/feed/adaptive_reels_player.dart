import 'package:material_ui/material_ui.dart';

import '../core/widgets/player_glyphs.dart';

import '../normal_video_player/utils/video_player_web_safe.dart';
import '../youtube_player/models/player_text_config.dart';
import 'feed_clip.dart';
import 'feed_models.dart';
import 'feed_widgets.dart';
import 'reel_comments_sheet.dart';
import 'reel_overlay.dart';

/// Play, pause, mute and move a reels feed from your own code.
class ReelsController extends ChangeNotifier {
  PageController? _pages;
  bool _playing = true;
  bool _muted;

  /// [muted] starts the feed without sound.
  ReelsController({this._muted = false});

  bool get isPlaying => _playing;
  bool get isMuted => _muted;

  void play() => _set(playing: true);
  void pause() => _set(playing: false);
  void mute() => _set(muted: true);
  void unmute() => _set(muted: false);

  void next() => _pages?.nextPage(
    duration: const Duration(milliseconds: 300),
    curve: Curves.easeOut,
  );

  void previous() => _pages?.previousPage(
    duration: const Duration(milliseconds: 300),
    curve: Curves.easeOut,
  );

  void _set({bool? playing, bool? muted}) {
    final nextPlaying = playing ?? _playing;
    final nextMuted = muted ?? _muted;
    if (nextPlaying == _playing && nextMuted == _muted) return;
    _playing = nextPlaying;
    _muted = nextMuted;
    notifyListeners();
  }
}

/// A full-height feed of short videos, swiped up and down.
///
/// [T] is your own item. Everything on screen is built from it, and every tap
/// is handed back to you: the package stores nothing.
class AdaptiveReelsPlayer<T> extends StatefulWidget {
  /// The videos you already have. Use [loadMore] to fetch them in pages, or
  /// both.
  final List<T> videos;

  /// Pages start at 0. An empty page means there are no more.
  final Future<List<T>> Function(int page)? loadMore;

  final ReelVideo Function(T item) video;
  final ReelChannel? Function(T item)? channel;
  final String? Function(T item)? description;

  /// Draws the description yourself, in place of [description].
  final Widget? Function(BuildContext context, T item)? descriptionBuilder;

  final List<ReelAction> Function(T item)? actions;
  final ReelComments<T>? comments;
  final ReelsController? controller;

  /// Opens your search screen. The button shows only with it.
  final VoidCallback? onSearch;

  /// Leaves the feed. The button shows only with it.
  final VoidCallback? onBack;

  /// Runs when the viewer leaves a video, with how far they watched it.
  final void Function(T item, Duration watched)? onView;

  final PlayerTextConfig text;

  const AdaptiveReelsPlayer({
    super.key,
    required this.video,
    this.videos = const [],
    this.loadMore,
    this.channel,
    this.description,
    this.descriptionBuilder,
    this.actions,
    this.comments,
    this.controller,
    this.onSearch,
    this.onBack,
    this.onView,
    this.text = const PlayerTextConfig(),
  });

  @override
  State<AdaptiveReelsPlayer<T>> createState() => _AdaptiveReelsPlayerState<T>();
}

class _AdaptiveReelsPlayerState<T> extends State<AdaptiveReelsPlayer<T>>
    with WidgetsBindingObserver {
  final PageController _pages = PageController();
  final FeedClipPool _pool = FeedClipPool();
  late ReelsController _control;
  late List<T> _items = [...widget.videos];
  final List<T> _fetched = [];

  int _index = 0;
  int _page = 0;
  bool _loading = false;
  bool _done = false;
  bool _loadFailed = false;
  bool _commentsOpen = false;
  bool _appActive = true;
  bool _onScreen = true;
  Duration _watched = Duration.zero;
  VideoPlayerController? _followed;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _attach(widget.controller ?? ReelsController());
    _fill();
    _loadMore();
  }

  void _attach(ReelsController control) {
    _control = control
      .._pages = _pages
      ..addListener(_changed);
  }

  void _detach() {
    _control
      ..removeListener(_changed)
      .._pages = null;
    if (widget.controller == null) _control.dispose();
  }

  @override
  void didUpdateWidget(AdaptiveReelsPlayer<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _control
        ..removeListener(_changed)
        .._pages = null;
      if (oldWidget.controller == null) _control.dispose();
      _attach(widget.controller ?? ReelsController());
    }
    _items = [...widget.videos, ..._fetched];
    if (_index >= _items.length) {
      _index = _items.isEmpty ? 0 : _items.length - 1;
    }
    _fill();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Another page on top stops the sound.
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
    _detach();
    _pool.dispose();
    _pages.dispose();
    super.dispose();
  }

  /// Loads the clips around the current one and runs only that one.
  void _fill() {
    if (_items.isEmpty) return;
    _pool.keep(_index, _items.length, (i) => widget.video(_items[i]));
    final clip = _pool[_index]!;
    clip.removeListener(_apply);
    clip.addListener(_apply);
    _apply();
  }

  void _apply() {
    for (var i = _index - 1; i <= _index + 1; i++) {
      _pool[i]?.run(
        i == _index && _control.isPlaying && _appActive && _onScreen,
        muted: _control.isMuted,
      );
    }
    final video = _pool[_index]?.controller;
    if (video != _followed) {
      _followed?.removeListener(_follow);
      _followed = video?..addListener(_follow);
    }
  }

  void _follow() {
    final position = _followed?.value.position ?? Duration.zero;
    if (position > _watched) _watched = position;
  }

  void _reportView() {
    if (_index < _items.length && _watched > Duration.zero) {
      widget.onView?.call(_items[_index], _watched);
    }
    _watched = Duration.zero;
  }

  void _changed() {
    _apply();
    if (mounted) setState(() {});
  }

  void _show(int index) {
    _reportView();
    _pool[_index]?.rewind();
    _followed?.removeListener(_follow);
    _followed = null;
    setState(() {
      _index = index;
      _commentsOpen = false;
    });
    // A new video starts playing even if the last one was paused.
    _control.play();
    _fill();
    if (index >= _items.length - 3) _loadMore();
  }

  Future<void> _loadMore() async {
    final load = widget.loadMore;
    if (load == null || _loading || _done) return;
    _loading = true;
    _loadFailed = false;
    try {
      final next = await load(_page);
      if (!mounted) return;
      _page++;
      _done = next.isEmpty;
      _fetched.addAll(next);
      setState(() => _items = [...widget.videos, ..._fetched]);
      _fill();
    } catch (_) {
      if (mounted) setState(() => _loadFailed = true);
    }
    _loading = false;
  }

  @override
  Widget build(BuildContext context) {
    final messages = widget.text.resolveFor(context);
    // The back button closes open comments before it leaves the feed.
    return PopScope(
      canPop: !_commentsOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _commentsOpen = false);
      },
      child: Directionality(
        textDirection: messages.resolveTextDirection(context),
        child: ColoredBox(
          color: const Color(0xFF0E1015),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (_items.isEmpty)
                Center(
                  child: _loadFailed
                      ? FilledButton(
                          onPressed: _loadMore,
                          child: Text(messages.retryText),
                        )
                      : const CircularProgressIndicator(color: Colors.white),
                )
              else
                PageView.builder(
                  controller: _pages,
                  scrollDirection: Axis.vertical,
                  // A mouse can drag it too, on the web and desktop.
                  scrollBehavior: const FeedScrollBehavior(),
                  onPageChanged: _show,
                  itemCount: _items.length,
                  itemBuilder: (context, index) => _Reel<T>(
                    key: ValueKey(widget.video(_items[index]).url),
                    player: widget,
                    item: _items[index],
                    clip: _pool[index],
                    messages: messages,
                    playing: _control.isPlaying,
                    onTogglePlay: () =>
                        _control.isPlaying ? _control.pause() : _control.play(),
                    onOpenComments: widget.comments == null
                        ? null
                        : () => setState(() => _commentsOpen = true),
                  ),
                ),
              PositionedDirectional(
                top: 0,
                start: 0,
                end: 0,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Row(
                      spacing: 8,
                      children: [
                        if (widget.onBack != null)
                          FeedRoundButton(
                            tooltip: messages.backText,
                            onTap: widget.onBack!,
                            background: Colors.transparent,
                            child: const BackButtonIcon(),
                          ),
                        const Spacer(),
                        if (widget.onSearch != null)
                          FeedRoundButton(
                            tooltip: messages.searchText,
                            onTap: widget.onSearch!,
                            background: Colors.transparent,
                            child: const PlayerGlyphIcon(Icons.search_rounded),
                          ),
                        FeedRoundButton(
                          tooltip: _control.isMuted
                              ? messages.unmuteAudioText
                              : messages.muteAudioText,
                          onTap: () => _control.isMuted
                              ? _control.unmute()
                              : _control.mute(),
                          background: Colors.transparent,
                          child: PlayerGlyphIcon(
                            _control.isMuted
                                ? Icons.volume_off_rounded
                                : Icons.volume_up_rounded,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (_commentsOpen && widget.comments != null) ...[
                GestureDetector(
                  onTap: () => setState(() => _commentsOpen = false),
                  child: const ColoredBox(color: Color(0x5905080E)),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: MediaQuery.viewInsetsOf(context).bottom,
                    ),
                    child: FractionallySizedBox(
                      heightFactor: 0.65,
                      child: ReelCommentsSheet<T>(
                        item: _items[_index],
                        comments: widget.comments!,
                        messages: messages,
                        onClose: () => setState(() => _commentsOpen = false),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// One page of the feed.
class _Reel<T> extends StatelessWidget {
  final AdaptiveReelsPlayer<T> player;
  final T item;
  final FeedClip? clip;
  final PlayerTextConfig messages;
  final bool playing;
  final VoidCallback onTogglePlay;
  final VoidCallback? onOpenComments;

  const _Reel({
    super.key,
    required this.player,
    required this.item,
    required this.clip,
    required this.messages,
    required this.playing,
    required this.onTogglePlay,
    this.onOpenComments,
  });

  @override
  Widget build(BuildContext context) {
    final clip = this.clip;
    final text = player.description?.call(item);
    final description =
        player.descriptionBuilder?.call(context, item) ??
        (text == null
            ? null
            : Text(
                text,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ));
    return Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTogglePlay,
          child: FeedClipView(
            clip: clip,
            thumbnail: player.video(item).thumbnail,
            messages: messages,
          ),
        ),
        const FeedShade(),
        if (!playing && clip?.controller != null)
          const IgnorePointer(child: Center(child: FeedPlayBadge())),
        PositionedDirectional(
          end: 10,
          bottom: 46,
          child: SafeArea(
            child: ReelActionRail(
              actions: player.actions?.call(item) ?? const [],
              messages: messages,
              onOpenComments: onOpenComments,
            ),
          ),
        ),
        PositionedDirectional(
          start: 14,
          end: 74,
          bottom: 36,
          child: SafeArea(
            child: ReelInfo(
              channel: player.channel?.call(item),
              description: description,
              messages: messages,
            ),
          ),
        ),
        if (clip != null)
          Positioned(
            left: 14,
            right: 14,
            bottom: 18,
            child: SafeArea(child: FeedProgressLine(clip: clip)),
          ),
      ],
    );
  }
}
