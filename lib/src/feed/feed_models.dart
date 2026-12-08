import 'package:flutter/widgets.dart';

/// One video of a feed: reels, stories, a slider or a card in a list.
class ReelVideo {
  final String url;

  /// Sent with the request, such as a token. A browser cannot add them.
  final Map<String, String> headers;

  /// Shown while the video loads.
  final ImageProvider? thumbnail;

  const ReelVideo({required this.url, this.headers = const {}, this.thumbnail});
}

/// Who posted the video.
class ReelChannel {
  final String name;
  final ImageProvider? avatar;
  final bool followed;

  /// The follow button shows only with it.
  final VoidCallback? onFollow;

  const ReelChannel({
    required this.name,
    this.avatar,
    this.followed = false,
    this.onFollow,
  });
}

/// The built-in buttons, plus your own.
enum ReelActionKind { like, comment, save, share, message, own, custom }

/// A button beside the video. One with nothing to do is not shown.
///
/// The package draws the look only: the count and whether it is on come from
/// you, and [onTap] saves them.
class ReelAction {
  final ReelActionKind kind;
  final Widget? icon;
  final Widget? activeIcon;
  final bool active;

  /// The text under the button. Built-in buttons have their own.
  final String? label;
  final int? count;
  final VoidCallback? onTap;

  /// Color behind the icon, and its corner radius (a circle by default).
  final Color? background;
  final double? radius;

  /// Draws the whole button, for [ReelAction.custom].
  final WidgetBuilder? builder;

  const ReelAction({
    required this.icon,
    required this.onTap,
    this.activeIcon,
    this.active = false,
    this.label,
    this.background,
    this.radius,
  }) : kind = ReelActionKind.own,
       count = null,
       builder = null;

  const ReelAction.like({
    required this.onTap,
    this.active = false,
    this.count,
    this.icon,
    this.activeIcon,
    this.label,
    this.background,
    this.radius,
  }) : kind = ReelActionKind.like,
       builder = null;

  /// With [onTap] left out, it opens the comments given to the player.
  const ReelAction.comment({
    this.onTap,
    this.count,
    this.icon,
    this.label,
    this.background,
    this.radius,
  }) : kind = ReelActionKind.comment,
       active = false,
       activeIcon = null,
       builder = null;

  const ReelAction.save({
    required this.onTap,
    this.active = false,
    this.count,
    this.icon,
    this.activeIcon,
    this.label,
    this.background,
    this.radius,
  }) : kind = ReelActionKind.save,
       builder = null;

  const ReelAction.share({
    required this.onTap,
    this.count,
    this.icon,
    this.label,
    this.background,
    this.radius,
  }) : kind = ReelActionKind.share,
       active = false,
       activeIcon = null,
       builder = null;

  const ReelAction.message({
    required this.onTap,
    this.icon,
    this.label,
    this.background,
    this.radius,
  }) : kind = ReelActionKind.message,
       count = null,
       active = false,
       activeIcon = null,
       builder = null;

  const ReelAction.custom({required this.builder})
    : kind = ReelActionKind.custom,
      icon = null,
      activeIcon = null,
      active = false,
      label = null,
      count = null,
      onTap = null,
      background = null,
      radius = null;
}

/// One comment under a video.
class ReelComment {
  final String id;
  final String author;
  final String text;
  final ImageProvider? avatar;
  final bool liked;
  final int likes;

  const ReelComment({
    required this.id,
    required this.author,
    required this.text,
    this.avatar,
    this.liked = false,
    this.likes = 0,
  });

  ReelComment copyWith({bool? liked, int? likes}) => ReelComment(
    id: id,
    author: author,
    text: text,
    avatar: avatar,
    liked: liked ?? this.liked,
    likes: likes ?? this.likes,
  );
}

/// Where comments come from and go to. The package keeps none of them.
class ReelComments<T> {
  /// Pages start at 0. An empty page means there are no more.
  final Future<List<ReelComment>> Function(T item, int page) load;

  /// Sends a new comment and returns it as your server saved it. Without it
  /// there is no text field.
  final Future<ReelComment> Function(T item, String text)? send;

  /// Likes or unlikes a comment. Without it there is no heart.
  final Future<void> Function(ReelComment comment)? like;

  const ReelComments({required this.load, this.send, this.like});
}

/// 12500 as "12.5K".
String compactCount(int count) {
  String short(double value, String unit) {
    final text = value.toStringAsFixed(1);
    return '${text.endsWith('.0') ? text.substring(0, text.length - 2) : text}$unit';
  }

  if (count >= 1000000) return short(count / 1000000, 'M');
  if (count >= 1000) return short(count / 1000, 'K');
  return '$count';
}
