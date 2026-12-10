import 'package:adaptive_video_player/adaptive_video_player.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import 'support/fake_video_platform.dart';

void main() {
  late FakeVideoPlatform platform;
  late AdaptivePlayerController controller;

  setUp(() {
    platform = FakeVideoPlatform();
    VideoPlayerPlatform.instance = platform;
    controller = AdaptivePlayerController();
  });

  Future<void> wait(WidgetTester tester, int seconds) async {
    for (var i = 0; i < seconds * 4; i++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
  }

  Future<void> show(WidgetTester tester, {bool isLive = true}) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AdaptiveVideoPlayer(
            config: VideoConfig(
              videoUrl: 'https://example.com/live.m3u8',
              isLive: isLive,
              controller: controller,
              errorBuilder: (_, _) => const Text('broken screen'),
              loadingBuilder: (_) => const Text('loading'),
              playerConfig: const YouTubePlayerConfig(
                playback: PlayerPlaybackConfig(autoPlay: true),
              ),
            ),
          ),
        ),
      ),
    );
    await wait(tester, 2);
    expect(controller.isPlaying, isTrue);
  }

  Future<void> leave(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await wait(tester, 6);
    expect(platform.alive, isEmpty);
  }

  int opened() => platform.calls.where((c) => c.startsWith('create')).length;

  testWidgets('a dropped live stream comes back by itself', (tester) async {
    await show(tester);
    platform.offline = true;
    platform.fail('Source error');
    await wait(tester, 40);
    expect(find.text('loading'), findsOneWidget);
    expect(find.text('broken screen'), findsNothing);
    expect(opened(), greaterThan(3));

    platform.offline = false;
    await wait(tester, 12);
    expect(find.text('loading'), findsNothing);
    expect(controller.isPlaying, isTrue);
    await leave(tester);
  });

  testWidgets('an engine that just stops is reconnected', (tester) async {
    await show(tester);
    platform.end();
    await wait(tester, 3);
    expect(opened(), 2);
    expect(controller.isPlaying, isTrue);
    await leave(tester);
  });

  testWidgets('a paused live stream comes back paused', (tester) async {
    await show(tester);
    await controller.pause();
    await wait(tester, 2);
    expect(opened(), 1);
    platform.fail('Source error');
    await wait(tester, 3);
    expect(opened(), 2);
    expect(controller.isPlaying, isFalse);
    await leave(tester);
  });

  testWidgets('after ten minutes the error screen shows', (tester) async {
    await show(tester);
    platform.offline = true;
    platform.fail('Source error');
    await wait(tester, 11 * 60);
    expect(find.text('broken screen'), findsOneWidget);
    final tries = opened();
    await wait(tester, 30);
    expect(opened(), tries);
    await leave(tester);
  });

  testWidgets('leaving while reconnecting stops trying', (tester) async {
    await show(tester);
    platform.offline = true;
    platform.fail('Source error');
    await wait(tester, 5);
    await leave(tester);
    final tries = opened();
    await wait(tester, 30);
    expect(opened(), tries);
  });

  testWidgets('a recorded video is not looped back at its end', (tester) async {
    await show(tester, isLive: false);
    platform.end();
    await wait(tester, 5);
    expect(opened(), 1);
    await leave(tester);
  });
}
