import 'package:material_ui/material_ui.dart';

import '../../core/extensions/player_duration_extensions.dart';
import '../../core/widgets/player_glyphs.dart';
import '../../core/widgets/player_tokens.dart';
import '../../youtube_player/models/youtube_player_config.dart';
import 'ad_screen.dart';
import 'cast_screens.dart';
import 'watch_session.dart';

/// A white or glass button used by the screens drawn over the video.
class WatchButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool solid;
  final VoidCallback onPressed;

  const WatchButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.solid = false,
  });

  @override
  Widget build(BuildContext context) {
    final style = FilledButton.styleFrom(
      backgroundColor: solid ? Colors.white : PlayerTokens.glass,
      foregroundColor: solid ? PlayerTokens.ink : Colors.white,
      minimumSize: const Size(0, 40),
      padding: const EdgeInsets.symmetric(horizontal: 18),
      textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
    final icon = this.icon;
    if (icon == null) {
      return FilledButton(
        style: style,
        onPressed: onPressed,
        child: Text(label),
      );
    }
    return FilledButton.icon(
      style: style,
      onPressed: onPressed,
      icon: PlayerGlyphIcon(icon, size: 16),
      label: Text(label),
    );
  }
}

/// A dimmed screen with a short message and its buttons in the middle.
class _WatchScreen extends StatelessWidget {
  final double dim;
  final IconData? icon;
  final String? message;
  final List<Widget> actions;

  /// A tap beside the buttons. The screen swallows taps either way.
  final VoidCallback? onTapOutside;

  const _WatchScreen({
    required this.dim,
    this.icon,
    this.message,
    this.actions = const [],
    this.onTapOutside,
  });

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    final message = this.message;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTapOutside ?? () {},
      child: ColoredBox(
        color: const Color(0xFF05080E).withValues(alpha: dim),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 10,
                children: [
                  if (icon != null)
                    PlayerGlyphIcon(icon, color: Colors.white, size: 30),
                  if (message != null)
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  if (actions.isNotEmpty)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 8,
                      children: actions,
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

/// The screens that take over the video: the device check, an ad, the TV,
/// resume, a cue, the lock after the free preview and the end of the video.
/// Nothing when there is none of these.
class WatchOverlays extends StatelessWidget {
  final WatchSession session;
  final PlayerTextConfig messages;
  final bool isFullScreen;
  final bool showEndScreen;
  final VoidCallback? onNext;
  final VoidCallback? onExitFullscreen;

  const WatchOverlays({
    super.key,
    required this.session,
    required this.messages,
    required this.isFullScreen,
    required this.showEndScreen,
    this.onExitFullscreen,
    this.onNext,
  });

  /// Whether one of these screens is up, so the controls under it can hide.
  static bool covers(WatchSession session, {required bool showEndScreen}) =>
      session.holding ||
      session.castPickerOpen ||
      (showEndScreen && session.ended && !session.endDismissed);

  /// Screens that must show even when the app turned the controls off.
  static bool required(WatchSession session) =>
      session.drmChecking ||
      session.drmDenied ||
      session.ad != null ||
      session.casting;

  @override
  Widget build(BuildContext context) {
    final Widget screen;
    final saved = session.resumeAt;
    final cue = session.cue;
    if (session.drmChecking) {
      screen = const ColoredBox(
        color: Color(0xFF05080E),
        child: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    } else if (session.drmDenied) {
      screen = _WatchScreen(
        dim: 1,
        icon: Icons.shield_outlined,
        message: messages.deviceNotAllowedText,
      );
    } else if (session.ad != null) {
      screen = AdScreen(session: session, messages: messages);
    } else if (session.casting) {
      screen = CastingScreen(session: session, messages: messages);
    } else if (session.castPickerOpen) {
      screen = CastPicker(session: session, messages: messages);
    } else if (session.locked) {
      final onLocked = session.config.preview?.onLocked;
      screen = _WatchScreen(
        dim: 0.78,
        icon: Icons.lock_outline_rounded,
        message: messages.previewEndedText,
        actions: [
          if (onLocked != null)
            WatchButton(
              label: messages.subscribeText,
              solid: true,
              onPressed: onLocked,
            ),
        ],
      );
    } else if (saved != null) {
      screen = _WatchScreen(
        dim: 0.5,
        message: '${messages.stoppedAtText} \u2066${saved.formatTime()}\u2069',
        actions: [
          WatchButton(
            label: messages.resumeText,
            icon: Icons.play_arrow_rounded,
            solid: true,
            onPressed: () => session.resume(fromSavedPosition: true),
          ),
          WatchButton(
            label: messages.startOverText,
            icon: Icons.replay_rounded,
            onPressed: () => session.resume(fromSavedPosition: false),
          ),
        ],
      );
    } else if (cue != null) {
      screen = ColoredBox(
        color: const Color(0x7305080E),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {},
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: Material(
                type: MaterialType.transparency,
                child: cue.builder(context, session.closeCue),
              ),
            ),
          ),
        ),
      );
    } else if (covers(session, showEndScreen: showEndScreen)) {
      final onNext = this.onNext;
      screen = _WatchScreen(
        dim: 0.5,
        onTapOutside: session.dismissEnd,
        actions: [
          if (onNext != null)
            WatchButton(
              label: messages.nextEpisodeText,
              icon: Icons.skip_next_rounded,
              solid: true,
              onPressed: onNext,
            ),
          WatchButton(
            label: messages.replayText,
            icon: Icons.replay_rounded,
            solid: onNext == null,
            onPressed: session.replay,
          ),
        ],
      );
    } else {
      return const SizedBox.shrink();
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        screen,
        // The screen covers the controls, so leaving fullscreen stays possible.
        if (isFullScreen && onExitFullscreen != null)
          PositionedDirectional(
            top: 12,
            start: 12,
            child: SafeArea(
              child: PlayerBarButton(
                tooltip: messages.exitFullscreenText,
                onTap: onExitFullscreen,
                child: const PlayerGlyphIcon(
                  Icons.fullscreen_exit_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
