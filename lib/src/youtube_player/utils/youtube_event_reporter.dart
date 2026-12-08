/// Turns YouTube player states into the events the normal player sends.
///
/// YouTube repeats states and sends buffering in between, so an event goes out
/// only when playback really changes.
class YouTubeEventReporter {
  static const int ended = 0;
  static const int playing = 1;
  static const int paused = 2;

  final void Function(String event, Map<String, dynamic> data) send;

  bool _initialized = false;
  int? _state;

  YouTubeEventReporter(this.send);

  /// The player is ready. [duration] is `null` when it is unknown or live.
  void ready({int? duration}) {
    if (_initialized) return;
    _initialized = true;
    send('video_initialized', {'duration': duration});
  }

  /// A new YouTube player state, with the position in seconds.
  void state(int value, {int position = 0}) {
    if (value != ended && value != playing && value != paused) return;
    final previous = _state;
    if (value == previous) return;
    _state = value;
    ready();
    if (value == playing) {
      send('video_played', {'position': position});
    } else if (value == paused) {
      if (previous == playing) send('video_paused', {'position': position});
    } else {
      send('video_ended', {});
    }
  }

  /// Starts over for another video.
  void reset() {
    _initialized = false;
    _state = null;
  }
}
