import 'package:video_player/video_player.dart';

/// A network controller. [onEnded] runs when the engine itself stops the
/// video, which on Windows and Linux is the only sign that a live stream lost
/// its connection.
VideoPlayerController networkController(
  Uri url, {
  required Map<String, String> headers,
  required VideoPlayerOptions options,
  VideoFormat? formatHint,
  void Function(VideoPlayerController controller)? onEnded,
}) => onEnded == null
    ? VideoPlayerController.networkUrl(
        url,
        httpHeaders: headers,
        formatHint: formatHint,
        videoPlayerOptions: options,
      )
    : _EndAwareController(
        url,
        httpHeaders: headers,
        formatHint: formatHint,
        videoPlayerOptions: options,
        onEnded: onEnded,
      );

class _EndAwareController extends VideoPlayerController {
  _EndAwareController(
    super.url, {
    super.httpHeaders,
    super.formatHint,
    super.videoPlayerOptions,
    required this.onEnded,
  }) : super.networkUrl() {
    addListener(_noteStop);
  }

  final void Function(VideoPlayerController controller) onEnded;
  bool _wasPlaying = false;
  DateTime? _stoppedAt;

  void _noteStop() {
    if (_wasPlaying && !value.isPlaying) _stoppedAt = DateTime.now();
    _wasPlaying = value.isPlaying;
  }

  // The engine saying "completed" is answered by video_player with a pause and
  // a seek to the end. A pause by the viewer has no such seek.
  @override
  Future<void> seekTo(Duration position) {
    final stopped = _stoppedAt;
    if (stopped != null &&
        !value.isPlaying &&
        position == value.duration &&
        DateTime.now().difference(stopped) < const Duration(seconds: 1)) {
      _stoppedAt = null;
      onEnded(this);
    }
    return super.seekTo(position);
  }
}
