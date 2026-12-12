import 'package:material_ui/material_ui.dart';

import '../../core/widgets/player_glyphs.dart';
import '../../core/widgets/player_tokens.dart';
import '../../feed/feed_widgets.dart';
import '../../youtube_player/models/youtube_player_config.dart';
import '../utils/video_player_web_safe.dart';
import 'watch_overlays.dart';
import 'watch_session.dart';

/// An ad over the video, with its label, its skip button and how far it is.
class AdScreen extends StatefulWidget {
  final WatchSession session;
  final PlayerTextConfig messages;

  const AdScreen({super.key, required this.session, required this.messages});

  @override
  State<AdScreen> createState() => _AdScreenState();
}

class _AdScreenState extends State<AdScreen> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // An ad nobody can see should not run out behind the app.
    final video = widget.session.adClip?.controller;
    if (state == AppLifecycleState.resumed) {
      widget.session.adResumed();
      video?.play();
    } else {
      video?.pause();
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    final messages = widget.messages;
    final ad = session.ad;
    final clip = session.adClip;
    if (ad == null || clip == null) return const SizedBox.shrink();
    final video = clip.controller;
    return ColoredBox(
      color: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: ad.onTap ?? () {},
            child: FeedClipView(clip: clip, messages: messages),
          ),
          PositionedDirectional(
            top: 12,
            end: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: PlayerTokens.ad,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                messages.adText,
                style: const TextStyle(
                  color: PlayerTokens.ink,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.none,
                ),
              ),
            ),
          ),
          if (video != null)
            ValueListenableBuilder<VideoPlayerValue>(
              valueListenable: video,
              builder: (context, value, _) {
                final skipAfter = ad.skipAfter;
                // The countdown also runs on the clock, so an ad whose video is
                // slow to move (on a TV, for one) can still be skipped.
                final shownAt = session.adShownAt;
                final elapsed = shownAt == null
                    ? Duration.zero
                    : DateTime.now().difference(shownAt);
                final played = value.position > elapsed
                    ? value.position
                    : elapsed;
                final wait = skipAfter == null
                    ? 0
                    : ((skipAfter - played).inMilliseconds / 1000).ceil();
                final total = value.duration.inMilliseconds;
                return Stack(
                  children: [
                    if (skipAfter != null)
                      PositionedDirectional(
                        end: 12,
                        bottom: 20,
                        child: WatchButton(
                          label: wait > 0
                              ? messages.skipAdInText.replaceAll(
                                  '{seconds}',
                                  '$wait',
                                )
                              : messages.skipAdText,
                          icon: wait > 0 ? null : Icons.skip_next_rounded,
                          onPressed: wait > 0 ? () {} : session.finishAd,
                        ),
                      ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: LinearProgressIndicator(
                        minHeight: 4,
                        value: total > 0
                            ? value.position.inMilliseconds / total
                            : 0,
                        color: PlayerTokens.ad,
                        backgroundColor: Colors.white24,
                      ),
                    ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}

/// Your banner, with the button that closes it.
class VideoBannerCard extends StatelessWidget {
  final WatchSession session;
  final PlayerTextConfig messages;

  const VideoBannerCard({
    super.key,
    required this.session,
    required this.messages,
  });

  @override
  Widget build(BuildContext context) {
    final banner = session.banner;
    if (banner == null) return const SizedBox.shrink();
    return Center(
      child: Material(
        color: PlayerTokens.menu,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 4, 4, 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 10,
            children: [
              Flexible(
                child: DefaultTextStyle.merge(
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                  child: banner.builder(context),
                ),
              ),
              PlayerBarButton(
                size: 34,
                tooltip: messages.closeText,
                onTap: session.closeBanner,
                child: const PlayerGlyphIcon(
                  Icons.close_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
