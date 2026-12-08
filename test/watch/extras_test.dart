import 'dart:io';

import 'package:adaptive_video_player/adaptive_video_player.dart';
import 'package:adaptive_video_player/src/normal_video_player/utils/video_player_web_safe.dart';
import 'package:adaptive_video_player/src/normal_video_player/watch/watch_session.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeController extends VideoPlayerController {
  _FakeController() : super.networkUrl(Uri.parse('https://a.com/v.mp4')) {
    value = const VideoPlayerValue(
      duration: Duration(minutes: 1),
      isInitialized: true,
    );
  }

  @override
  Future<void> play() async => value = value.copyWith(isPlaying: true);

  @override
  Future<void> pause() async => value = value.copyWith(isPlaying: false);

  @override
  Future<void> seekTo(Duration position) async =>
      value = value.copyWith(position: position);

  void at(int seconds) =>
      value = value.copyWith(position: Duration(seconds: seconds));
}

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakeController video;

  Future<WatchSession> watching(VideoConfig config) async {
    video = _FakeController();
    final session = WatchSession(config)..watch(video);
    await _settle();
    return session;
  }

  test('a refused or failing device check keeps the video stopped', () async {
    for (final check in <Future<bool> Function(String)>[
      (_) async => false,
      (_) => throw StateError('no licence'),
    ]) {
      final session = await watching(
        VideoConfig(
          videoUrl: 'a',
          drm: DrmConfig(licenseUrl: 'l', check: check),
        ),
      );
      await _settle();
      expect(session.drmDenied, isTrue);
      await video.play();
      expect(video.value.isPlaying, isFalse);
    }
  });

  test('an allowed device plays', () async {
    final session = await watching(
      VideoConfig(
        videoUrl: 'a',
        drm: DrmConfig(licenseUrl: 'l', check: (url) async => url == 'l'),
        playerConfig: const YouTubePlayerConfig(
          playback: PlayerPlaybackConfig(autoPlay: true),
        ),
      ),
    );
    await _settle();
    expect(session.holding, isFalse);
    expect(video.value.isPlaying, isTrue);
  });

  test('jumping past two ads starts only the later one, once', () async {
    final session = await watching(
      const VideoConfig(
        videoUrl: 'a',
        ads: [
          VideoAd(url: 'https://a.com/1.mp4', at: Duration(seconds: 10)),
          VideoAd(url: 'https://a.com/2.mp4', at: Duration(seconds: 20)),
        ],
      ),
    );
    await video.play();
    video.at(30);
    expect(session.ad?.url, endsWith('2.mp4'));
    expect(video.value.isPlaying, isFalse);

    session.finishAd();
    expect(session.ad, isNull);
    expect(video.value.isPlaying, isTrue);
    video.at(40);
    expect(session.ad, isNull);
    session.dispose();
  });

  test('a banner shows for its time and stays closed', () async {
    final session = await watching(
      VideoConfig(
        videoUrl: 'a',
        banners: [
          VideoBanner(
            at: const Duration(seconds: 5),
            duration: const Duration(seconds: 10),
            builder: (_) => const SizedBox(),
          ),
        ],
      ),
    );
    video.at(6);
    expect(session.banner, isNotNull);
    video.at(16);
    expect(session.banner, isNull);
    video.at(6);
    session.closeBanner();
    video.at(7);
    expect(session.banner, isNull);
  });

  test('casting stops the video here until the TV is left', () async {
    CastConfig cast({CastDevice? on}) =>
        CastConfig(onSelect: (_, _) {}, onStop: () {}, playingOn: on);
    final session = await watching(VideoConfig(videoUrl: 'a', cast: cast()));
    await video.play();

    session.config = VideoConfig(
      videoUrl: 'a',
      cast: cast(
        on: const CastDevice(id: '1', name: 'TV'),
      ),
    );
    session.configChanged();
    expect(session.casting, isTrue);
    expect(video.value.isPlaying, isFalse);

    session.config = VideoConfig(videoUrl: 'a', cast: cast());
    session.configChanged();
    expect(video.value.isPlaying, isTrue);
  });

  group('download', () {
    late HttpServer server;
    late Directory folder;
    var status = HttpStatus.ok;

    setUp(() async {
      // The test binding answers 400 to every request unless told not to.
      HttpOverrides.global = null;
      status = HttpStatus.ok;
      folder = await Directory.systemTemp.createTemp('downloads');
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((request) async {
        request.response.statusCode = status;
        final body = List<int>.filled(4096, 7);
        request.response.contentLength = body.length;
        request.response.add(body);
        await request.response.close();
      });
    });

    tearDown(() async {
      await server.close(force: true);
      await folder.delete(recursive: true);
    });

    VideoDownload download(String name, {void Function(String)? onDone}) =>
        VideoDownload(
          url: 'http://127.0.0.1:${server.port}/$name',
          savePath: () async => '${folder.path}/$name',
          onDone: onDone,
        );

    test('saves the file, finds it again and deletes it', () async {
      String? done;
      final first = download('v.mp4', onDone: (path) => done = path);
      await first.start();
      expect(first.status, DownloadStatus.done);
      expect(File(done!).lengthSync(), 4096);

      final again = download('v.mp4');
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(again.status, DownloadStatus.done);

      await again.remove();
      expect(File(done!).existsSync(), isFalse);
      expect(again.status, DownloadStatus.idle);
    });

    test('a refused request leaves no file behind', () async {
      status = HttpStatus.forbidden;
      final refused = download('v.mp4');
      await refused.start();
      expect(refused.status, DownloadStatus.failed);
      expect(folder.listSync(), isEmpty);
    });

    test('streams cannot be saved', () {
      expect(download('live.m3u8').isSupported, isFalse);
    });
  });
}
