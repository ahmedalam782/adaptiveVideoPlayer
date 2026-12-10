import 'package:adaptive_video_player/adaptive_video_player.dart';
import 'package:adaptive_video_player/src/normal_video_player/utils/video_player_web_safe.dart';
import 'package:adaptive_video_player/src/normal_video_player/watch/watch_session.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// A video that only remembers what it was told.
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

void main() {
  late _FakeController video;

  Future<WatchSession> watching(VideoConfig config) async {
    video = _FakeController();
    final session = WatchSession(config)..watch(video);
    await Future<void>.delayed(Duration.zero);
    return session;
  }

  test('a saved position waits for an answer, then continues there', () async {
    final progress = <int>[];
    final session = await watching(
      VideoConfig(
        videoUrl: 'a',
        startAt: const Duration(seconds: 30),
        onProgress: (position, _) => progress.add(position.inSeconds),
      ),
    );
    await video.play();
    expect(video.value.isPlaying, isFalse);
    expect(progress, isEmpty, reason: 'the saved place must not be lost');

    await session.resume(fromSavedPosition: true);
    expect(video.value.position.inSeconds, 30);
    expect(video.value.isPlaying, isTrue);
    expect(progress, [30]);
  });

  test('the free preview locks, goes back to its edge and unlocks', () async {
    final session = await watching(
      const VideoConfig(
        videoUrl: 'a',
        preview: FreePreview(until: Duration(seconds: 20)),
      ),
    );
    await video.play();
    video.at(50);
    expect(session.locked, isTrue);
    expect(video.value.position.inSeconds, 20);
    await video.play();
    expect(video.value.isPlaying, isFalse);

    session.config = const VideoConfig(videoUrl: 'a');
    session.configChanged();
    expect(session.locked, isFalse);
    expect(video.value.isPlaying, isTrue);
  });

  test('a cue opens when played over, once, and not when jumped', () async {
    final session = await watching(
      VideoConfig(
        videoUrl: 'a',
        cues: [
          VideoCue(
            at: const Duration(seconds: 10),
            builder: (_, _) => const SizedBox(),
          ),
        ],
      ),
    );
    await video.play();
    video.at(40);
    expect(session.cue, isNull);

    video.at(9);
    video.at(10);
    expect(session.cue, isNotNull);
    expect(video.value.isPlaying, isFalse);

    session.closeCue();
    video.at(9);
    video.at(10);
    expect(session.cue, isNull);
  });

  test('the end is reported once and the intro can be skipped', () async {
    var completed = 0;
    final session = await watching(
      VideoConfig(
        videoUrl: 'a',
        skipIntro: const SkipRange(Duration(seconds: 2), Duration(seconds: 8)),
        onCompleted: () => completed++,
      ),
    );
    video.at(3);
    expect(session.introVisible, isTrue);
    await session.skipIntro();
    expect(video.value.position.inSeconds, 8);
    expect(session.introVisible, isFalse);

    video.at(60);
    video.at(60);
    expect(session.ended, isTrue);
    expect(completed, 1);
    await session.replay();
    expect(session.ended, isFalse);
  });
}
