import 'package:material_ui/material_ui.dart';

import 'video_player_web_safe.dart';

final Expando<ValueNotifier<VoidCallback?>> _openMenus =
    Expando<ValueNotifier<VoidCallback?>>();

/// How to close the menu open over [controller], or null when none is open.
///
/// Lets the system Back button close a menu before it leaves anything.
ValueNotifier<VoidCallback?> openMenuOf(VideoPlayerController controller) =>
    _openMenus[controller] ??= ValueNotifier<VoidCallback?>(null);
