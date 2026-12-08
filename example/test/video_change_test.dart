import 'package:adaptive_video_player/adaptive_video_player.dart';
import 'package:adaptive_video_player/src/normal_video_player/widgets/normal_fullscreen_overlay.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import 'support/fake_video_platform.dart';

const _first = 'https://example.com/one.mp4';
const _second = 'https://example.com/two.mp4';

const _episodes = [
  VideoEpisode(id: '1', number: 1, title: 'One', videoUrl: _first),
  VideoEpisode(id: '2', number: 2, title: 'Two', videoUrl: _second),
];

void main() {
  late FakeVideoPlatform platform;
  late List<String> events;

  setUp(() {
    platform = FakeVideoPlatform();
    VideoPlayerPlatform.instance = platform;
    events = [];
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
  }

  Future<void> show(
    WidgetTester tester,
    String url, {
    List<VideoEpisode>? episodes,
  }) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AdaptiveVideoPlayer(
            config: VideoConfig(
              videoUrl: url,
              episodes: episodes,
              onAnalyticsEvent: (name, _) => events.add(name),
            ),
          ),
        ),
      ),
    );
    await settle(tester);
  }

  Future<void> playPastTheStart(WidgetTester tester) async {
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await settle(tester);
    await settle(tester);
    platform.calls.clear();
    events.clear();
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 6));
  }

  void expectSecondFromTheStartAndPlaying() {
    expect(platform.calls, contains('create $_second'));
    expect(platform.calls.where((c) => c.startsWith('create')), hasLength(1));
    expect(platform.calls.where((c) => c.startsWith('seek')), isEmpty);
    expect(platform.calls.any((c) => c.startsWith('play')), isTrue);
    expect(platform.alive, hasLength(1));
    expect(events.where((e) => e == 'video_initialized'), hasLength(1));
  }

  testWidgets('a new videoUrl plays the new video', (tester) async {
    await show(tester, _first);
    await playPastTheStart(tester);

    await show(tester, _second);
    await settle(tester);

    expectSecondFromTheStartAndPlaying();
    await close(tester);
  });

  testWidgets('the next episode starts from the beginning', (tester) async {
    await show(tester, _first, episodes: _episodes);
    await playPastTheStart(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
    await settle(tester);
    if (!platform.calls.contains('create $_second')) {
      await tester.tap(find.byTooltip('Next Episode').first);
      await settle(tester);
    }
    await settle(tester);

    expectSecondFromTheStartAndPlaying();

    // The app catching up with the episode must not load it again.
    platform.calls.clear();
    await show(tester, _second, episodes: _episodes);
    expect(platform.calls.where((c) => c.startsWith('create')), isEmpty);
    await close(tester);
  });

  testWidgets('a new video keeps the viewer in fullscreen', (tester) async {
    await show(tester, _first);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
    await settle(tester);

    await show(tester, _second);
    await settle(tester);

    expect(find.byType(NormalFullscreenOverlay), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle(tester);
    await close(tester);
  });

  testWidgets('a broken next video leaves fullscreen to show the error', (
    tester,
  ) async {
    await show(tester, _first);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
    await settle(tester);

    await show(tester, 'https://example.com/broken.mp4');
    await settle(tester);
    await settle(tester);

    expect(find.text('Retry'), findsOneWidget);
    expect(find.byType(NormalFullscreenOverlay), findsNothing);
    await close(tester);
  });

  testWidgets('a video replaced while loading never starts', (tester) async {
    platform.holdLoading = true;
    await show(tester, _first);
    await show(tester, _second);
    platform.finishLoading();
    await settle(tester);

    expect(platform.alive, hasLength(1));
    await close(tester);
  });
}
