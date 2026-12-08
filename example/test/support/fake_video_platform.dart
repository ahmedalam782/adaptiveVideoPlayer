import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

/// A video backend with no network and no sound, so widget tests can drive
/// the real controls.
class FakeVideoPlatform extends VideoPlayerPlatform {
  final Map<int, StreamController<VideoEvent>> _events = {};
  final Map<int, Duration> _position = {};
  int _nextId = 0;

  /// Every call the player made, newest last.
  final List<String> calls = [];

  /// Players created and not yet disposed.
  Iterable<int> get alive => _events.keys;

  /// Drops the connection of the newest player.
  void fail(String message) => _events[_events.keys.last]!.addError(
    PlatformException(code: '', message: message),
  );

  /// New videos fail to load, as with no connection.
  bool offline = false;

  /// The engine of the newest player stops by itself, as Windows does when a
  /// live stream is cut.
  void end() => _events[_events.keys.last]!.add(
    VideoEvent(eventType: VideoEventType.completed),
  );

  static const Duration length = Duration(minutes: 10);

  /// Keeps new videos loading until [finishLoading].
  bool holdLoading = false;
  final List<StreamController<VideoEvent>> _waiting = [];

  void finishLoading() {
    for (final events in _waiting) {
      if (!events.isClosed) _ready(events);
    }
    _waiting.clear();
  }

  void _ready(StreamController<VideoEvent> events) => events.add(
    VideoEvent(
      eventType: VideoEventType.initialized,
      duration: length,
      size: const Size(1280, 720),
    ),
  );

  @override
  Future<void> init() async {}

  int _create(String uri) {
    final id = _nextId++;
    // A cancel future of this zone, so disposing completes under fake time.
    final events = StreamController<VideoEvent>(onCancel: () async {});
    _events[id] = events;
    _position[id] = Duration.zero;
    if (offline ||
        uri.contains('broken') ||
        uri.contains('missing') ||
        uri.contains('does-not-exist') ||
        uri.contains('invalid')) {
      events.addError(
        PlatformException(code: 'VideoError', message: 'Source error 404'),
      );
    } else if (holdLoading) {
      _waiting.add(events);
    } else {
      _ready(events);
    }
    calls.add('create $uri');
    return id;
  }

  @override
  Future<int?> create(DataSource dataSource) async =>
      _create(dataSource.uri ?? dataSource.asset ?? '');

  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async =>
      _create(options.dataSource.uri ?? options.dataSource.asset ?? '');

  @override
  Stream<VideoEvent> videoEventsFor(int playerId) => _events[playerId]!.stream;

  @override
  Future<void> dispose(int playerId) async {
    calls.add('dispose $playerId');
    unawaited(_events.remove(playerId)?.close());
  }

  void _emitPlaying(int playerId, bool playing) {
    final events = _events[playerId];
    if (events == null || events.isClosed) return;
    events.add(
      VideoEvent(
        eventType: VideoEventType.isPlayingStateUpdate,
        isPlaying: playing,
      ),
    );
  }

  @override
  Future<void> play(int playerId) async {
    calls.add('play $playerId');
    _emitPlaying(playerId, true);
  }

  @override
  Future<void> pause(int playerId) async {
    calls.add('pause $playerId');
    _emitPlaying(playerId, false);
  }

  @override
  Future<void> setLooping(int playerId, bool looping) async {}

  @override
  Future<void> setVolume(int playerId, double volume) async {
    calls.add('volume $volume');
  }

  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {
    calls.add('speed $speed');
  }

  @override
  Future<void> seekTo(int playerId, Duration position) async {
    calls.add('seek ${position.inSeconds}');
    _position[playerId] = position;
  }

  @override
  Future<Duration> getPosition(int playerId) async =>
      _position[playerId] ?? Duration.zero;

  @override
  Future<void> setMixWithOthers(bool mixWithOthers) async {}

  @override
  Widget buildView(int playerId) => const ColoredBox(color: Color(0xFF223344));

  @override
  Widget buildViewWithOptions(VideoViewOptions options) =>
      buildView(options.playerId);
}
