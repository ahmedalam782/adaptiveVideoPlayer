import 'package:material_ui/material_ui.dart';

import '../../core/constants/player_strings.dart';
import '../../core/widgets/player_tokens.dart';
import '../../youtube_player/models/youtube_player_config.dart';
import '../utils/live_dvr_window.dart';
import '../utils/video_player_web_safe.dart';

/// The seek bar of a live broadcast that keeps its past: drag back to a
/// moment already shown, and press the live button to return to the edge.
/// Draws nothing when the stream keeps no past.
class AdaptiveLiveDvrBar extends StatelessWidget {
  const AdaptiveLiveDvrBar({
    super.key,
    required this.controller,
    this.styling,
    this.messages,
    this.padding = const EdgeInsets.fromLTRB(16, 0, 16, 4),
    this.inline = false,
  });

  /// Sits inside the control bar's own row: no padding, and a plain live tag
  /// where the stream keeps no past.
  final bool inline;
  final EdgeInsets padding;
  final VideoPlayerController controller;
  final PlayerStyleConfig? styling;
  final PlayerTextConfig? messages;

  static String _behind(Duration d) {
    final total = d.inSeconds.abs();
    final h = total ~/ 3600;
    final m = (total % 3600) ~/ 60;
    final s = total % 60;
    String two(int n) => n.toString().padLeft(2, '0');
    return h > 0 ? '-$h:${two(m)}:${two(s)}' : '-${two(m)}:${two(s)}';
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        // Android and the web players report the stream's window as the
        // duration; Apple's gives nothing, so the playlist is read instead.
        final own =
            value.duration >= LiveDvrTracker.minimumWindow &&
                value.duration < openLiveDuration
            ? LiveWindow(start: Duration.zero, end: value.duration)
            : null;
        final notifier = liveWindows[controller];
        if (notifier == null) {
          return own == null
              ? const SizedBox.shrink()
              : _bar(context, value, own);
        }
        return ValueListenableBuilder<LiveWindow?>(
          valueListenable: notifier,
          builder: (context, window, _) {
            return _bar(context, value, window ?? own);
          },
        );
      },
    );
  }

  Widget _bar(
    BuildContext context,
    VideoPlayerValue value,
    LiveWindow? window,
  ) {
    if (window == null && !inline) return const SizedBox.shrink();
    final position = value.position;
    final atEdge = window == null || window.isAtEdge(position);
    final iconColor = styling?.iconColor ?? Colors.white;
    final shown = window == null
        ? Duration.zero
        : Duration(
            milliseconds: position.inMilliseconds.clamp(
              window.start.inMilliseconds,
              window.end.inMilliseconds,
            ),
          );
    final liveText = messages?.liveText ?? PlayerStrings.live;
    final goLive = messages?.goLiveText ?? 'GO LIVE';

    final liveButton = GestureDetector(
      onTap: atEdge
          ? null
          : () => controller.seekTo(window.end - const Duration(seconds: 4)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: atEdge ? PlayerTokens.live : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: atEdge ? PlayerTokens.live : Colors.white70,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              margin: const EdgeInsets.only(right: 5),
              decoration: BoxDecoration(
                color: atEdge ? Colors.white : PlayerTokens.live,
                shape: BoxShape.circle,
              ),
            ),
            Text(
              atEdge ? liveText : goLive,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Padding(
        padding: inline ? EdgeInsets.zero : padding,
        child: LayoutBuilder(
          builder: (context, constraints) {
            // A tiny player has no room to drag in: the button alone, made
            // smaller if even that does not fit.
            if (constraints.maxWidth < 120) {
              return Align(
                alignment: Alignment.centerRight,
                heightFactor: 1,
                child: FittedBox(fit: BoxFit.scaleDown, child: liveButton),
              );
            }
            return Row(
              children: [
                if (window == null)
                  const Spacer()
                else
                  Expanded(
                    child: SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        trackHeight: 3,
                        thumbShape: const RoundSliderThumbShape(
                          enabledThumbRadius: 6,
                        ),
                        overlayShape: const RoundSliderOverlayShape(
                          overlayRadius: 14,
                        ),
                        activeTrackColor: PlayerTokens.live,
                        inactiveTrackColor: iconColor.withValues(alpha: 0.3),
                        thumbColor: atEdge ? PlayerTokens.live : iconColor,
                      ),
                      child: Slider(
                        min: window.start.inMilliseconds.toDouble(),
                        max: window.end.inMilliseconds.toDouble(),
                        value: shown.inMilliseconds.toDouble(),
                        onChanged: (v) => controller.seekTo(
                          Duration(milliseconds: v.round()),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(width: 8),
                // Scales down before it can push the row past its width.
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: (constraints.maxWidth - 8) * 0.75,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!atEdge) ...[
                          Text(
                            _behind(window.end - position),
                            style: TextStyle(
                              color: iconColor.withValues(alpha: 0.85),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        liveButton,
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
