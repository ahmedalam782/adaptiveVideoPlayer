import 'package:material_ui/material_ui.dart';

import 'adaptive_glassmorphic_container.dart';

/// The colors and shapes shared by every part of the player chrome.
abstract final class PlayerTokens {
  static const Color accent = Color(0xFF4D8DFF);

  /// Icon color on a white button.
  static const Color ink = Color(0xFF10131A);
  static const Color glass = Color(0x9E0E1118);
  static const Color glassBorder = Color(0x1AFFFFFF);

  /// Used instead of [glass] when `useGlassmorphicControls` is off.
  static const Color surface = Color(0xF20E1118);
  static const Color menu = Color(0xF512151D);

  /// Everything that marks an ad.
  static const Color ad = Color(0xFFFFC53D);
  static const Color menuBorder = Color(0x17FFFFFF);
  static const Color menuHeader = Color(0xFF9AA3B2);
  static const Color live = Color(0xFFE5383F);

  /// Darkening behind the top and bottom controls.
  static const Color scrimTop = Color(0x8C05080E);
  static const Color scrimBottom = Color(0x7305080E);
}

/// A glass (or, with [blurred] off, solid) rounded panel.
class PlayerGlass extends StatelessWidget {
  final Widget? child;
  final bool blurred;
  final Color? color;
  final BorderRadius borderRadius;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;

  const PlayerGlass({
    super.key,
    this.child,
    this.blurred = true,
    this.color,
    this.borderRadius = const BorderRadius.all(Radius.circular(18)),
    this.width,
    this.height,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    if (blurred) {
      return AdaptiveGlassmorphicContainer(
        blur: 16,
        color: color ?? PlayerTokens.glass,
        borderColor: PlayerTokens.glassBorder,
        customBorderRadius: borderRadius,
        shadows: const [],
        width: width,
        height: height,
        padding: padding,
        child: child ?? const SizedBox.expand(),
      );
    }
    return Container(
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? PlayerTokens.surface,
        borderRadius: borderRadius,
        border: Border.all(color: PlayerTokens.glassBorder),
      ),
      child: child,
    );
  }
}

/// An icon in a square touch target on the control bar.
class PlayerBarButton extends StatelessWidget {
  final String tooltip;
  final VoidCallback? onTap;
  final double size;
  final Widget child;

  const PlayerBarButton({
    super.key,
    required this.tooltip,
    required this.onTap,
    required this.child,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      waitDuration: const Duration(milliseconds: 500),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Center(child: child),
        ),
      ),
    );
  }
}

/// A small labelled pill, such as the current speed or quality.
class PlayerBarChip extends StatelessWidget {
  final String label;
  final String tooltip;
  final VoidCallback? onTap;
  final Color color;

  const PlayerBarChip({
    super.key,
    required this.label,
    required this.tooltip,
    required this.onTap,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      waitDuration: const Duration(milliseconds: 500),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          height: 40,
          child: Center(
            widthFactor: 1,
            child: Container(
              height: 28,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    textDirection: TextDirection.ltr,
                    style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      height: 1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
