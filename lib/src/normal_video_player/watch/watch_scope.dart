import 'package:flutter/widgets.dart';

import 'watch_session.dart';

/// Hands the viewing session to the controls without passing it through every
/// bar and menu.
class WatchScope extends InheritedNotifier<WatchSession> {
  const WatchScope({
    super.key,
    required WatchSession session,
    required super.child,
  }) : super(notifier: session);

  static WatchSession? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<WatchScope>()?.notifier;
}
