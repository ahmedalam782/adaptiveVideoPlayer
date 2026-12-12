import 'dart:async';

import 'package:adaptive_video_player_cast/adaptive_video_player_cast.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeBackend implements CastBackend {
  FakeBackend({this.supported = true});

  @override
  final bool supported;

  final devicesController = StreamController<List<CastTarget>>.broadcast();
  final phaseController = StreamController<CastRemotePhase>.broadcast();

  final calls = <String>[];
  bool acceptConnection = true;
  Map<String, Object?>? lastLoad;

  @override
  Stream<List<CastTarget>> get devices => devicesController.stream;

  @override
  Stream<CastRemotePhase> get phase => phaseController.stream;

  @override
  Future<void> init(String appId) async => calls.add('init:$appId');

  @override
  Future<void> startDiscovery() async => calls.add('startDiscovery');

  @override
  Future<void> stopDiscovery() async => calls.add('stopDiscovery');

  @override
  Future<bool> connect(String deviceId) async {
    calls.add('connect:$deviceId');
    return acceptConnection;
  }

  @override
  Future<void> load(
    String url, {
    required String contentType,
    required Duration position,
    required bool live,
    String? title,
  }) async {
    calls.add('load');
    lastLoad = {
      'url': url,
      'contentType': contentType,
      'position': position,
      'live': live,
      'title': title,
    };
  }

  @override
  Future<void> play() async => calls.add('play');

  @override
  Future<void> pause() async => calls.add('pause');

  @override
  Future<void> seekBy(Duration offset) async =>
      calls.add('seekBy:${offset.inSeconds}');

  @override
  Future<void> stop() async => calls.add('stop');

  @override
  Future<void> dispose() async {}
}

class FakeAirPlay extends AirPlayPicker {
  int shown = 0;

  @override
  Future<void> show() async => shown++;
}

const _url = 'https://example.com/movie.mp4';
const _tv = CastTarget(id: 'tv1', name: 'Living room');

Future<void> _tick() => Future<void>.delayed(Duration.zero);

void main() {
  late FakeBackend backend;
  late FakeAirPlay airPlay;
  late AdaptiveCastController cast;

  setUp(() async {
    backend = FakeBackend();
    airPlay = FakeAirPlay();
    cast = AdaptiveCastController(backend: backend, airPlayPicker: airPlay);
    await cast.init();
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    cast.dispose();
  });

  test('devices found by the backend are in the config', () async {
    expect(cast.config(_url).devices, isEmpty);

    backend.devicesController.add([_tv]);
    await _tick();

    final devices = cast.config(_url).devices;
    expect(devices.map((d) => d.name), ['Living room']);
    expect(devices.single.id, 'tv1');
  });

  test('opening the list starts the search, and it stops by itself', () async {
    final quick = AdaptiveCastController(
      backend: backend,
      searchFor: const Duration(milliseconds: 20),
    );
    await quick.init();
    quick.config(_url).onOpenPicker!();
    await _tick();
    expect(backend.calls, contains('startDiscovery'));
    expect(backend.calls, isNot(contains('stopDiscovery')));

    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(backend.calls, contains('stopDiscovery'));
    quick.dispose();
  });

  test('choosing a TV plays the video there from the same second', () async {
    backend.devicesController.add([_tv]);
    await _tick();

    final config = cast.config(_url, title: 'Movie');
    config.onSelect(config.devices.single, const Duration(seconds: 42));
    await _tick();
    await _tick();

    expect(backend.calls, containsAllInOrder(['connect:tv1', 'load']));
    expect(backend.lastLoad, {
      'url': _url,
      'contentType': 'video/mp4',
      'position': const Duration(seconds: 42),
      'live': false,
      'title': 'Movie',
    });
    expect(cast.playingOn, _tv);
    expect(cast.config(_url).playingOn?.id, 'tv1');
    expect(backend.calls, contains('stopDiscovery'));
  });

  test('a TV that refuses leaves the video on the phone', () async {
    backend.acceptConnection = false;
    backend.devicesController.add([_tv]);
    await _tick();

    final config = cast.config(_url);
    config.onSelect(config.devices.single, Duration.zero);
    await _tick();
    await _tick();

    expect(cast.playingOn, isNull);
    expect(cast.lastError, isNotNull);
    expect(backend.calls, isNot(contains('load')));
  });

  Future<void> castToTv() async {
    backend.devicesController.add([_tv]);
    await _tick();
    final config = cast.config(_url);
    config.onSelect(config.devices.single, Duration.zero);
    await _tick();
    await _tick();
  }

  test('pause on the TV is shown, and the button resumes it', () async {
    await castToTv();

    backend.phaseController.add(CastRemotePhase.playing);
    await _tick();
    expect(cast.config(_url).isPlaying, isTrue);

    backend.phaseController.add(CastRemotePhase.paused);
    await _tick();
    expect(cast.config(_url).isPlaying, isFalse);

    cast.config(_url).onPlayPause!();
    await _tick();
    expect(backend.calls.last, 'play');

    backend.phaseController.add(CastRemotePhase.playing);
    await _tick();
    cast.config(_url).onPlayPause!();
    await _tick();
    expect(backend.calls.last, 'pause');
  });

  test('the ten second buttons jump on the TV', () async {
    await castToTv();
    cast.config(_url).onSeekBy!(const Duration(seconds: -10));
    cast.config(_url).onSeekBy!(const Duration(seconds: 10));
    await _tick();
    expect(backend.calls, containsAllInOrder(['seekBy:-10', 'seekBy:10']));
  });

  test('stop brings the video back and stops the TV', () async {
    await castToTv();
    cast.config(_url).onStop();
    await _tick();

    expect(cast.playingOn, isNull);
    expect(backend.calls.last, 'stop');
  });

  test('the video ending on the TV brings it back to the phone', () async {
    await castToTv();
    backend.phaseController.add(CastRemotePhase.playing);
    await _tick();
    backend.phaseController.add(CastRemotePhase.idle);
    await _tick();

    expect(cast.playingOn, isNull);
  });

  test('idle while the TV is still loading does not leave', () async {
    await castToTv();
    backend.phaseController.add(CastRemotePhase.idle);
    await _tick();

    expect(cast.playingOn, isNotNull);
  });

  test('losing the TV brings the video back', () async {
    await castToTv();
    backend.phaseController.add(CastRemotePhase.disconnected);
    await _tick();

    expect(cast.playingOn, isNull);
  });

  test('a live video is sent as live', () async {
    backend.devicesController.add([_tv]);
    await _tick();
    final config = cast.config(_url, isLive: true);
    config.onSelect(config.devices.single, const Duration(seconds: 90));
    await _tick();
    await _tick();

    expect(backend.lastLoad!['live'], isTrue);
  });

  test('a platform with no casting does nothing', () async {
    final none = FakeBackend(supported: false);
    final off = AdaptiveCastController(backend: none);
    await off.init();
    off.config(_url).onOpenPicker!();
    await _tick();

    expect(off.supported, isFalse);
    expect(none.calls, isEmpty);
    expect(off.config(_url).devices, isEmpty);
    off.dispose();
  });

  group('AirPlay row', () {
    test('is not there on Android', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      expect(cast.config(_url).devices, isEmpty);
    });

    test('is there on iOS and opens the system sheet', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      backend.devicesController.add([_tv]);
      await _tick();

      final config = cast.config(_url);
      expect(config.devices.map((d) => d.id), ['tv1', 'airplay']);

      config.onSelect(config.devices.last, Duration.zero);
      await _tick();

      expect(airPlay.shown, 1);
      expect(backend.calls, isNot(contains('connect:airplay')));
      expect(cast.playingOn, isNull);
    });

    test('can be turned off', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      final plain = AdaptiveCastController(backend: backend, airPlay: false);
      expect(plain.config(_url).devices, isEmpty);
      plain.dispose();
    });
  });

  test('the content type follows the link', () {
    expect(
      AdaptiveCastController.contentTypeOf('https://a.com/live.m3u8?x=1'),
      'application/x-mpegURL',
    );
    expect(
      AdaptiveCastController.contentTypeOf('https://a.com/v.MPD'),
      'application/dash+xml',
    );
    expect(
      AdaptiveCastController.contentTypeOf('https://a.com/v.webm'),
      'video/webm',
    );
    expect(
      AdaptiveCastController.contentTypeOf('https://a.com/v'),
      'video/mp4',
    );
  });
}
