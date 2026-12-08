import 'video_player_web_safe.dart';

/// A browser reports a dropped stream as an error, so [onEnded] is not needed.
VideoPlayerController networkController(
  Uri url, {
  required Map<String, String> headers,
  required VideoPlayerOptions options,
  VideoFormat? formatHint,
  void Function(VideoPlayerController controller)? onEnded,
}) => VideoPlayerController.networkUrl(
  url,
  httpHeaders: headers,
  formatHint: formatHint,
  videoPlayerOptions: options,
);
