import 'live_dvr_window.dart';
import 'video_player_web_safe.dart';

/// The controllers that are playing a live stream.
final Expando<bool> liveControllers = Expando<bool>();

/// When a live stream was paused at its edge.
final Expando<DateTime> _pausedAtEdge = Expando<DateTime>();

/// Pauses [controller]. Every play/pause button goes through here, so a live
/// stream behaves the same whichever one the viewer taps.
Future<void> pausePlayback(VideoPlayerController controller) {
  final window = liveWindows[controller]?.value;
  // A stream with no known past has nowhere to watch from but its edge.
  final atEdge = window == null || window.isAtEdge(controller.value.position);
  _pausedAtEdge[controller] = liveControllers[controller] == true && atEdge
      ? DateTime.now()
      : null;
  return controller.pause();
}

/// Plays [controller] again. A live stream that was watched at its edge goes on
/// from the edge, not from the moment it was paused: it jumps over the time it
/// stood still, and the player holds the jump inside what the stream still has.
Future<void> resumePlayback(VideoPlayerController controller) async {
  final pausedAt = _pausedAtEdge[controller];
  _pausedAtEdge[controller] = null;
  if (pausedAt != null) {
    await controller.seekTo(
      controller.value.position + DateTime.now().difference(pausedAt),
    );
  }
  await controller.play();
}
