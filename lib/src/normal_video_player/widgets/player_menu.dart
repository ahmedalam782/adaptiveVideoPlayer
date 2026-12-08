import 'package:material_ui/material_ui.dart';

import '../../core/widgets/player_glyphs.dart';
import '../../core/widgets/player_tokens.dart';
import '../../youtube_player/models/player_icon_config.dart';
import '../../youtube_player/models/player_style_config.dart';

/// The width of a menu floating over a wide player.
const double playerMenuWidth = 220;

/// The widest a menu sheet gets on a phone or tablet.
const double playerMenuSheetWidth = 420;

/// A small card that floats above the button that opened it.
class PlayerMenuCard extends StatelessWidget {
  final PlayerStyleConfig? styling;
  final double width;
  final Widget child;

  const PlayerMenuCard({
    super.key,
    this.styling,
    this.width = playerMenuWidth,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(
              color: Color(0x66000000),
              blurRadius: 28,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: Material(
          color: styling?.settingsBackgroundColor ?? PlayerTokens.menu,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: PlayerTokens.menuBorder),
          ),
          clipBehavior: Clip.antiAlias,
          child: child,
        ),
      ),
    );
  }
}

/// A menu that sits at the bottom of a phone or tablet, with a grab handle.
class PlayerMenuSheet extends StatelessWidget {
  final PlayerStyleConfig? styling;
  final Widget child;

  const PlayerMenuSheet({super.key, this.styling, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: playerMenuSheetWidth),
        child: Material(
          color: styling?.settingsBackgroundColor ?? PlayerTokens.menu,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: PlayerTokens.menuBorder),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(top: 8, bottom: 2),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Flexible(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

/// The small title of a menu, with a way back when it was opened from another.
class PlayerMenuHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;

  const PlayerMenuHeader({super.key, required this.title, this.onBack});

  @override
  Widget build(BuildContext context) {
    final text = Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
      child: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: PlayerTokens.menuHeader,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
    if (onBack == null) {
      return Align(alignment: AlignmentDirectional.centerStart, child: text);
    }
    return InkWell(
      onTap: onBack,
      borderRadius: BorderRadius.circular(10),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 8),
            child: PlayerGlyphIcon(
              Icons.arrow_back,
              color: PlayerTokens.menuHeader,
              size: 14,
              textDirection: Directionality.of(context),
            ),
          ),
          Flexible(child: text),
        ],
      ),
    );
  }
}

/// One choice in a list: what it is, an optional note and a check when chosen.
class PlayerMenuChoice extends StatelessWidget {
  final String label;
  final String? note;
  final bool selected;
  final Color color;
  final Color accent;
  final VoidCallback onTap;

  const PlayerMenuChoice({
    super.key,
    required this.label,
    this.note,
    required this.selected,
    this.color = Colors.white,
    this.accent = PlayerTokens.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: selected
            ? Colors.white.withValues(alpha: 0.07)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            constraints: const BoxConstraints(minHeight: 40),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: color,
                      fontSize: 13,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
                if (note != null) ...[
                  const SizedBox(width: 10),
                  Text(
                    note!,
                    style: const TextStyle(
                      color: PlayerTokens.menuHeader,
                      fontSize: 11,
                    ),
                  ),
                ],
                const SizedBox(width: 10),
                SizedBox(
                  width: 18,
                  child: selected
                      ? PlayerGlyphIcon(
                          Icons.check_rounded,
                          color: accent,
                          size: 18,
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One line of the settings menu: what it is and what is chosen.
class PlayerMenuRow extends StatelessWidget {
  final PlayerStyleConfig? styling;
  final PlayerIcon? icon;
  final IconData fallbackIcon;
  final String title;

  /// What is chosen now. A row with none is a plain button.
  final String? value;
  final VoidCallback onTap;

  const PlayerMenuRow({
    super.key,
    this.styling,
    this.icon,
    required this.fallbackIcon,
    required this.title,
    this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = styling?.iconColor ?? Colors.white;
    final value = this.value;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          children: [
            PlayerIcon.resolve(
              context,
              icon: icon,
              fallbackIcon: fallbackIcon,
              defaultColor: color,
              defaultSize: 18,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    styling?.settingItemTextStyle ??
                    TextStyle(
                      color: color,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),
            if (value != null) ...[
              const SizedBox(width: 10),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 90),
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: PlayerTokens.menuHeader,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              PlayerGlyphIcon(
                Icons.chevron_right,
                color: color.withValues(alpha: 0.5),
                size: 14,
                textDirection: Directionality.of(context),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
