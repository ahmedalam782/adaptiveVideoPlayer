import 'package:material_ui/material_ui.dart';

import '../core/widgets/player_glyphs.dart';
import '../core/widgets/player_tokens.dart';
import '../youtube_player/models/player_text_config.dart';
import 'feed_models.dart';
import 'feed_widgets.dart';

/// The comments of one video, over the lower part of it.
class ReelCommentsSheet<T> extends StatefulWidget {
  final T item;
  final ReelComments<T> comments;
  final PlayerTextConfig messages;
  final VoidCallback onClose;

  const ReelCommentsSheet({
    super.key,
    required this.item,
    required this.comments,
    required this.messages,
    required this.onClose,
  });

  @override
  State<ReelCommentsSheet<T>> createState() => _ReelCommentsSheetState<T>();
}

class _ReelCommentsSheetState<T> extends State<ReelCommentsSheet<T>> {
  final _text = TextEditingController();
  final List<ReelComment> _comments = [];
  int _page = 0;
  bool _loading = false;
  bool _done = false;

  /// What is on its way to the server.
  String? _sending;

  @override
  void initState() {
    super.initState();
    _loadMore();
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _loadMore() async {
    if (_loading || _done) return;
    setState(() => _loading = true);
    try {
      final next = await widget.comments.load(widget.item, _page);
      if (!mounted) return;
      _page++;
      _done = next.isEmpty;
      _comments.addAll(next);
    } catch (_) {
      // Scrolling again asks again.
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _send() async {
    final send = widget.comments.send;
    final text = _text.text.trim();
    if (send == null || text.isEmpty || _sending != null) return;
    setState(() => _sending = text);
    _text.clear();
    try {
      final saved = await send(widget.item, text);
      if (mounted) setState(() => _comments.insert(0, saved));
    } catch (_) {
      // Not sent: give the words back.
      if (mounted) _text.text = text;
    }
    if (mounted) setState(() => _sending = null);
  }

  Future<void> _like(ReelComment comment) async {
    final index = _comments.indexOf(comment);
    final liked = !comment.liked;
    setState(
      () => _comments[index] = comment.copyWith(
        liked: liked,
        likes: comment.likes + (liked ? 1 : -1),
      ),
    );
    try {
      await widget.comments.like!(comment);
    } catch (_) {
      if (mounted) setState(() => _comments[index] = comment);
    }
  }

  @override
  Widget build(BuildContext context) {
    final messages = widget.messages;
    final sending = _sending;
    return Material(
      color: PlayerTokens.menu,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
        child: Column(
          children: [
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    messages.commentsText,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                PlayerBarButton(
                  tooltip: messages.closeText,
                  onTap: widget.onClose,
                  size: 32,
                  child: const PlayerGlyphIcon(
                    Icons.close_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ],
            ),
            Expanded(
              child: _comments.isEmpty && sending == null
                  ? Center(
                      child: _loading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                              messages.noCommentsText,
                              style: const TextStyle(
                                color: PlayerTokens.menuHeader,
                                fontSize: 12,
                              ),
                            ),
                    )
                  : NotificationListener<ScrollNotification>(
                      onNotification: (scroll) {
                        if (scroll.metrics.extentAfter < 80) _loadMore();
                        return false;
                      },
                      child: ListView(
                        padding: EdgeInsets.zero,
                        children: [
                          if (sending != null)
                            Opacity(
                              opacity: 0.6,
                              child: _CommentRow(
                                comment: ReelComment(
                                  id: '',
                                  author: messages.sendingText,
                                  text: sending,
                                ),
                              ),
                            ),
                          for (final comment in _comments)
                            _CommentRow(
                              comment: comment,
                              onLike: widget.comments.like == null
                                  ? null
                                  : () => _like(comment),
                            ),
                        ],
                      ),
                    ),
            ),
            if (widget.comments.send != null)
              Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _text,
                      onSubmitted: (_) => _send(),
                      textInputAction: TextInputAction.send,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: messages.writeCommentText,
                        hintStyle: const TextStyle(
                          color: PlayerTokens.menuHeader,
                          fontSize: 12,
                        ),
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.09),
                        border: OutlineInputBorder(
                          borderSide: BorderSide.none,
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  FeedRoundButton(
                    tooltip: messages.sendText,
                    onTap: _send,
                    size: 32,
                    radius: 10,
                    background: PlayerTokens.accent,
                    child: const PlayerGlyphIcon(Icons.send_rounded, size: 16),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _CommentRow extends StatelessWidget {
  final ReelComment comment;
  final VoidCallback? onLike;

  const _CommentRow({required this.comment, this.onLike});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          FeedAvatar(image: comment.avatar, name: comment.author, size: 30),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  comment.author,
                  style: const TextStyle(
                    color: PlayerTokens.menuHeader,
                    fontSize: 11,
                  ),
                ),
                Text(
                  comment.text,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ],
            ),
          ),
          if (onLike != null)
            InkWell(
              onTap: onLike,
              child: Column(
                children: [
                  PlayerGlyphIcon(
                    comment.liked
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    size: 16,
                    color: comment.liked ? PlayerTokens.live : Colors.white70,
                  ),
                  if (comment.likes > 0)
                    Text(
                      compactCount(comment.likes),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 10,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
