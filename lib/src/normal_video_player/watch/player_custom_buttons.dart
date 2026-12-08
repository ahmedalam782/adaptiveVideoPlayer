import 'package:material_ui/material_ui.dart';

import '../../core/widgets/player_tokens.dart';
import '../models/watch_options.dart';
import 'watch_scope.dart';

/// Your own buttons on a control bar. Takes no room when there are none.
class PlayerCustomButtons extends StatelessWidget {
  final Color color;

  const PlayerCustomButtons({super.key, this.color = Colors.white});

  /// The buttons given to the player around [context].
  static List<PlayerButton> of(BuildContext context) =>
      WatchScope.maybeOf(context)?.config.buttons ?? const [];

  @override
  Widget build(BuildContext context) {
    final buttons = of(context);
    if (buttons.isEmpty) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final button in buttons)
          PlayerBarButton(
            size: 32,
            tooltip: button.label,
            onTap: button.onTap,
            child: Icon(button.icon, color: color, size: 20),
          ),
      ],
    );
  }
}
