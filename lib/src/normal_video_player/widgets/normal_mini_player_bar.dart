import 'package:material_ui/material_ui.dart';

import '../../core/constants/player_strings.dart';
import '../../core/widgets/player_glyphs.dart';
import '../../core/widgets/player_tokens.dart';
import '../../youtube_player/models/player_text_config.dart';
import '../utils/video_player_web_safe.dart';
import 'adaptive_video_surface.dart';

/// The mini player on a phone: a bar along the bottom with a small picture,
/// the title, play or pause, close and a progress line.
class NormalMiniPlayerBar extends StatelessWidget {
  final VideoPlayerController controller;
  final String title;
  final String? subtitle;
  final PlayerTextConfig? messages;
  final VoidCallback onClose;
  final VoidCallback? onExpand;

  const NormalMiniPlayerBar({
    super.key,
    required this.controller,
    required this.title,
    this.subtitle,
    this.messages,
    required this.onClose,
    this.onExpand,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xF512151D),
      elevation: 14,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onExpand,
        child: SizedBox(
          height: 66,
          child: ValueListenableBuilder(
            valueListenable: controller,
            builder: (context, VideoPlayerValue value, _) {
              final total = value.duration.inMilliseconds;
              final progress = total > 0
                  ? (value.position.inMilliseconds / total).clamp(0.0, 1.0)
                  : 0.0;
              return Stack(
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 8,
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: SizedBox(
                            width: 90,
                            height: 50,
                            child: ColoredBox(
                              color: Colors.black,
                              child: Center(
                                child: AspectRatio(
                                  aspectRatio:
                                      (value.isInitialized &&
                                          value.aspectRatio > 0)
                                      ? value.aspectRatio
                                      : 16 / 9,
                                  child: VideoPlayer(
                                    controller,
                                    key: AdaptiveVideoSurface.keyForController(
                                      controller,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFFF5F7FA),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (subtitle != null && subtitle!.isNotEmpty)
                                Text(
                                  subtitle!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0xFF9AA3B2),
                                    fontSize: 11,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        _BarButton(
                          icon: value.isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          tooltip: value.isPlaying
                              ? (messages?.pauseText ?? PlayerStrings.pause)
                              : (messages?.playText ?? PlayerStrings.play),
                          onTap: () => value.isPlaying
                              ? controller.pause()
                              : controller.play(),
                        ),
                        _BarButton(
                          icon: Icons.close_rounded,
                          tooltip:
                              messages?.closeMiniPlayerText ??
                              PlayerStrings.closeMiniPlayer,
                          onTap: onClose,
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: SizedBox(
                        height: 3,
                        child: LinearProgressIndicator(
                          value: progress,
                          backgroundColor: const Color(0x2EFFFFFF),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            PlayerTokens.accent,
                          ),
                        ),
                      ),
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

class _BarButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _BarButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: PlayerGlyphIcon(icon, color: Colors.white, size: 20),
          ),
        ),
      ),
    );
  }
}
