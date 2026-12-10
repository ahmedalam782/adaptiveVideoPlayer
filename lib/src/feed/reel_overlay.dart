import 'package:material_ui/material_ui.dart';

import '../core/widgets/player_glyphs.dart';
import '../core/widgets/player_tokens.dart';
import '../youtube_player/models/player_text_config.dart';
import 'feed_models.dart';
import 'feed_widgets.dart';

/// The column of buttons beside a video.
class ReelActionRail extends StatelessWidget {
  final List<ReelAction> actions;
  final PlayerTextConfig messages;

  /// Opens the built-in comments, when the player was given some.
  final VoidCallback? onOpenComments;

  const ReelActionRail({
    super.key,
    required this.actions,
    required this.messages,
    this.onOpenComments,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        for (final action in actions)
          if (action.builder != null)
            action.builder!(context)
          else if (action.onTap != null ||
              (action.kind == ReelActionKind.comment && onOpenComments != null))
            _ActionButton(
              action: action,
              messages: messages,
              onTap: action.onTap ?? onOpenComments!,
            ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final ReelAction action;
  final PlayerTextConfig messages;
  final VoidCallback onTap;

  const _ActionButton({
    required this.action,
    required this.messages,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final active = action.active;
    final (IconData icon, String name, Color color) = switch (action.kind) {
      ReelActionKind.like => (
        active ? Icons.favorite_rounded : Icons.favorite_border_rounded,
        messages.likeText,
        active ? PlayerTokens.live : Colors.white,
      ),
      ReelActionKind.comment => (
        Icons.mode_comment_outlined,
        messages.commentsText,
        Colors.white,
      ),
      ReelActionKind.save => (
        active ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
        active ? messages.savedText : messages.saveText,
        Colors.white,
      ),
      ReelActionKind.share => (
        Icons.share_rounded,
        messages.shareText,
        Colors.white,
      ),
      ReelActionKind.message => (
        Icons.send_rounded,
        messages.messageText,
        Colors.white,
      ),
      _ => (Icons.circle_outlined, '', Colors.white),
    };
    final count = action.count;
    // A like or a comment shows its number; the rest show their name.
    final label =
        action.label ??
        (count != null
            ? compactCount(count)
            : action.kind == ReelActionKind.like ||
                  action.kind == ReelActionKind.comment
            ? ''
            : name);

    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 3,
      children: [
        FeedRoundButton(
          tooltip: label.isEmpty ? name : label,
          onTap: onTap,
          background: action.background,
          radius: action.radius,
          child:
              (active ? action.activeIcon : null) ??
              action.icon ??
              PlayerGlyphIcon(icon, color: color),
        ),
        if (label.isNotEmpty)
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );
  }
}

/// The channel and the description, at the bottom of a video.
class ReelInfo extends StatelessWidget {
  final ReelChannel? channel;
  final Widget? description;
  final PlayerTextConfig messages;

  const ReelInfo({
    super.key,
    required this.messages,
    this.channel,
    this.description,
  });

  @override
  Widget build(BuildContext context) {
    final channel = this.channel;
    final description = this.description;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        if (channel != null)
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              FeedAvatar(image: channel.avatar, name: channel.name),
              Flexible(
                child: Text(
                  channel.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (channel.onFollow != null)
                FilledButton(
                  onPressed: channel.onFollow,
                  style: FilledButton.styleFrom(
                    backgroundColor: channel.followed
                        ? PlayerTokens.glass
                        : Colors.white,
                    foregroundColor: channel.followed
                        ? Colors.white
                        : PlayerTokens.ink,
                    minimumSize: const Size(0, 28),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    textStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  child: Text(
                    channel.followed
                        ? messages.followingText
                        : messages.followText,
                  ),
                ),
            ],
          ),
        ?description,
      ],
    );
  }
}
