// The stepper widgets below are kept for apps that use them directly.
// ignore_for_file: deprecated_member_use_from_same_package

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../youtube_player/models/player_style_config.dart';
import '../../youtube_player/models/player_text_config.dart';
import '../utils/player_chrome_utils.dart';
import '../utils/video_player_web_safe.dart';
import '../../core/widgets/player_glyphs.dart';
import '../../core/widgets/player_tokens.dart';
import 'adaptive_player_settings_sheet.dart';
import 'player_menu.dart';

/// Playback speed list for Windows, web, tablet and phone.
///
/// [asSheet] sits at the bottom of the player. Otherwise it is a small card.
class ResponsiveSpeedPanel extends StatelessWidget {
  final VideoPlayerController controller;
  final PlayerStyleConfig? styling;
  final PlayerTextConfig? messages;
  final VoidCallback? onClose;

  /// Bottom sheet used on phone and tablet surfaces.
  final bool asSheet;

  /// Narrows the card on a very small player.
  final double? maxWidth;

  static const List<double> defaultSpeeds = [0.75, 1.0, 1.25, 1.5, 2.0];

  const ResponsiveSpeedPanel({
    super.key,
    required this.controller,
    this.styling,
    this.messages,
    this.onClose,
    this.asSheet = false,
    this.maxWidth,
  });

  @override
  Widget build(BuildContext context) {
    final list = AdaptivePlayerSettingsSheet(
      initialPage: SettingsPage.speed,
      controller: controller,
      styling: styling,
      messages: messages,
      onDismiss: onClose ?? () {},
    );
    return asSheet
        ? PlayerMenuSheet(styling: styling, child: list)
        : PlayerMenuCard(
            styling: styling,
            width: math.min(playerMenuWidth, maxWidth ?? playerMenuWidth),
            child: list,
          );
  }
}

/// Previous name. Prefer [ResponsiveSpeedPanel].
typedef AdaptiveSpeedStepperPopup = ResponsiveSpeedPanel;

/// Full-width speed stepper used on a phone or tablet.
@Deprecated('The player shows a list now. This will be removed in 3.0.0.')
class ResponsiveSpeedSheet extends StatelessWidget {
  final VideoPlayerController controller;
  final VoidCallback? onClose;
  final String Function(double speed) formatLabel;
  final String normalLabel;

  const ResponsiveSpeedSheet({
    super.key,
    required this.controller,
    required this.formatLabel,
    required this.normalLabel,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: PlayerTokens.menu,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 10, 8, 14),
          child: ValueListenableBuilder<VideoPlayerValue>(
            valueListenable: controller,
            builder: (context, value, _) {
              final speeds = ResponsiveSpeedPanel.defaultSpeeds;
              final current = PlayerChromeUtils.nearestSpeed(
                value.playbackSpeed,
                speeds,
              );
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: ResponsiveSpeedStepper(
                      speeds: speeds,
                      current: current,
                      formatLabel: formatLabel,
                      normalLabel: normalLabel,
                      onSelected: controller.setPlaybackSpeed,
                    ),
                  ),
                  if (onClose != null)
                    IconButton(
                      onPressed: onClose,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints.tightFor(
                        width: 36,
                        height: 36,
                      ),
                      icon: const PlayerGlyphIcon(
                        Icons.close_rounded,
                        color: Colors.white,
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Discrete speed stops. Each number sits under its own step.
@Deprecated('The player shows a list now. This will be removed in 3.0.0.')
class ResponsiveSpeedStepper extends StatelessWidget {
  final List<double> speeds;
  final double current;
  final String Function(double speed) formatLabel;
  final String normalLabel;
  final ValueChanged<double> onSelected;

  const ResponsiveSpeedStepper({
    super.key,
    required this.speeds,
    required this.current,
    required this.formatLabel,
    required this.normalLabel,
    required this.onSelected,
  });

  void _selectAt(List<double> ordered, double dx, double width) {
    final index = PlayerChromeUtils.speedIndexAt(
      dx: dx,
      width: width,
      count: ordered.length,
      rtl: false,
    );
    onSelected(ordered[index]);
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final ordered = isRtl ? speeds.reversed.toList() : speeds;
    final currentIndex = ordered.indexWhere(
      (speed) => (speed - current).abs() < 0.05,
    );
    final slowIndex = ordered.indexWhere(
      (speed) => (speed - speeds.first).abs() < 0.05,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (details) =>
              _selectAt(ordered, details.localPosition.dx, width),
          onHorizontalDragStart: (details) =>
              _selectAt(ordered, details.localPosition.dx, width),
          onHorizontalDragUpdate: (details) =>
              _selectAt(ordered, details.localPosition.dx, width),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 28,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      ResponsiveSpeedTrack(
                        count: ordered.length,
                        fromIndex: slowIndex < 0 ? 0 : slowIndex,
                        toIndex: currentIndex < 0 ? 0 : currentIndex,
                      ),
                      Row(
                        children: [
                          for (final speed in ordered)
                            Expanded(
                              child: Center(
                                child: ResponsiveSpeedStepDot(
                                  key: ValueKey('speed-stop-$speed'),
                                  selected: (speed - current).abs() < 0.05,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    for (final speed in ordered)
                      Expanded(
                        child: ResponsiveSpeedStop(
                          label: formatLabel(speed),
                          caption: speed == 1.0 ? normalLabel : null,
                          selected: (current - speed).abs() < 0.05,
                          onTap: () => onSelected(speed),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Line that runs through the speed steps, filled up to the selected stop.
@Deprecated('The player shows a list now. This will be removed in 3.0.0.')
class ResponsiveSpeedTrack extends StatelessWidget {
  final int count;
  final int fromIndex;
  final int toIndex;

  const ResponsiveSpeedTrack({
    super.key,
    required this.count,
    required this.fromIndex,
    required this.toIndex,
  });

  @override
  Widget build(BuildContext context) {
    if (count <= 1) return const SizedBox.shrink();
    final start = fromIndex < toIndex ? fromIndex : toIndex;
    final end = fromIndex < toIndex ? toIndex : fromIndex;
    return Row(
      textDirection: TextDirection.ltr,
      children: [
        for (var i = 0; i < count; i++)
          Expanded(
            child: Row(
              textDirection: TextDirection.ltr,
              children: [
                Expanded(
                  child: Container(
                    height: 2,
                    color: i == 0
                        ? Colors.transparent
                        : (i > start && i <= end
                              ? Colors.white
                              : Colors.white24),
                  ),
                ),
                Expanded(
                  child: Container(
                    height: 2,
                    color: i == count - 1
                        ? Colors.transparent
                        : (i >= start && i < end
                              ? Colors.white
                              : Colors.white24),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// The marker drawn on a speed number.
@Deprecated('The player shows a list now. This will be removed in 3.0.0.')
class ResponsiveSpeedStepDot extends StatelessWidget {
  final bool selected;

  const ResponsiveSpeedStepDot({super.key, required this.selected});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      width: selected ? 18 : 8,
      height: selected ? 18 : 8,
      decoration: BoxDecoration(
        color: selected ? Colors.white : Colors.white70,
        shape: BoxShape.circle,
      ),
    );
  }
}

/// One speed label, centered on its slider stop.
@Deprecated('The player shows a list now. This will be removed in 3.0.0.')
class ResponsiveSpeedStop extends StatelessWidget {
  final String label;
  final String? caption;
  final bool selected;
  final VoidCallback onTap;

  const ResponsiveSpeedStop({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.caption,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? Colors.white : Colors.white70,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              fontSize: 13,
            ),
          ),
          if (caption != null)
            Text(
              caption!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }
}
