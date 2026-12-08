import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Fullscreen overlay scaffold container for normal video player.
class NormalFullscreenOverlay extends StatelessWidget {
  final Widget child;
  final VoidCallback? onExitFullscreen;
  final TextDirection? textDirection;

  const NormalFullscreenOverlay({
    super.key,
    required this.child,
    this.onExitFullscreen,
    this.textDirection,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveDirection =
        textDirection ?? Directionality.maybeOf(context) ?? TextDirection.ltr;
    // Back is handled by the player's own PopScope. A second one here would
    // leave fullscreen while Back was only meant to close a menu.
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () {
          onExitFullscreen?.call();
        },
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: Colors.black,
          body: Directionality(
            textDirection: effectiveDirection,
            child: SizedBox.expand(child: child),
          ),
        ),
      ),
    );
  }
}
