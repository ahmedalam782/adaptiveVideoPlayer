import 'dart:async';

import 'package:adaptive_video_player/src/normal_video_player/widgets/normal_fullscreen_overlay.dart';
import 'package:adaptive_video_player/adaptive_video_player.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
// Comes with the package under test.
// ignore: depend_on_referenced_packages
import 'package:video_player/video_player.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import 'support/fake_video_platform.dart';

const _url = 'https://example.com/movie.mp4';
const _qualities = [
  VideoQuality(title: '720p', url: _url),
  VideoQuality(title: '360p', url: 'https://example.com/small.mp4'),
];

const _arabic = PlayerTextConfig(
  languageCode: 'ar',
  textDirection: TextDirection.rtl,
  playerSettingsText: 'إعدادات المشغل',
);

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

  Future<void> open(
    WidgetTester tester, {
    PlayerTextConfig text = const PlayerTextConfig(),
  }) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AdaptiveVideoPlayer(
            config: VideoConfig(
              videoUrl: _url,
              qualities: _qualities,
              onAnalyticsEvent: (name, _) => events.add(name),
              playerConfig: YouTubePlayerConfig(text: text),
            ),
          ),
        ),
      ),
    );
    await settle(tester);
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 6));
  }

  testWidgets('a window shows a menu as a card above its button', (
    tester,
  ) async {
    await open(tester);
    final button = tester.getRect(find.byTooltip('Speed').first);
    await tester.tap(find.byTooltip('Speed').first);
    await settle(tester);

    final menu = tester.getRect(find.text('1.25x'));
    expect(menu.bottom, lessThan(button.top));
    expect((menu.left - button.center.dx).abs(), lessThan(220));
    await close(tester);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('the countdown after the end plays the next episode', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const second = 'https://example.com/second.mp4';
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AdaptiveVideoPlayer(
            config: VideoConfig(
              videoUrl: _url,
              episodes: [
                VideoEpisode(id: '1', number: 1, title: 'One', videoUrl: _url),
                VideoEpisode(
                  id: '2',
                  number: 2,
                  title: 'Two',
                  videoUrl: second,
                ),
              ],
              playerConfig: YouTubePlayerConfig(
                playback: PlayerPlaybackConfig(
                  nextEpisodeCountdown: Duration(seconds: 2),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await settle(tester);

    platform.end();
    await settle(tester);
    expect(platform.calls, isNot(contains('create $second')));

    await tester.pump(const Duration(seconds: 3));
    await settle(tester);

    expect(platform.calls, contains('create $second'));
    expect(platform.calls, contains('play 1'));
    await close(tester);
  });

  testWidgets('Escape closes an open menu', (tester) async {
    await open(tester);
    await tester.tap(find.byTooltip('Settings').first);
    await settle(tester);
    expect(find.text('Quality'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle(tester);

    expect(find.text('Quality'), findsNothing);
    await close(tester);
  });

  testWidgets('arrow keys follow a left-to-right timeline in Arabic', (
    tester,
  ) async {
    await open(tester, text: _arabic);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await settle(tester);

    expect(platform.calls, contains('seek 10'));
    await close(tester);
  });

  testWidgets('skipping with the keyboard or a double tap is reported', (
    tester,
  ) async {
    await open(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await settle(tester);
    expect(events.where((e) => e == 'video_seek'), hasLength(1));

    final player = tester.getRect(find.byType(AdaptiveVideoPlayer));
    final spot = Offset(player.right - player.width / 4, player.center.dy - 60);
    await tester.tapAt(spot, kind: PointerDeviceKind.touch);
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tapAt(spot, kind: PointerDeviceKind.touch);
    await settle(tester);
    expect(events.where((e) => e == 'video_seek'), hasLength(2));
    await close(tester);
  });

  testWidgets('a dropped connection reloads where the video stopped', (
    tester,
  ) async {
    const dropped = 'tcp: ffurl_read returned 0xffffd8ba';
    await open(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await settle(tester);
    await settle(tester);
    platform.calls.clear();

    events.clear();
    platform.fail(dropped);
    await settle(tester);
    await settle(tester);

    expect(platform.calls, containsAllInOrder(['seek 10', 'play 1']));
    expect(find.text('Retry'), findsNothing);

    // It drops again before playing on: now the viewer decides.
    platform.fail(dropped);
    await settle(tester);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.textContaining('ffurl_read'), findsNothing);

    platform.calls.clear();
    await tester.tap(find.text('Retry'));
    await settle(tester);
    expect(platform.calls, containsAllInOrder(['seek 10', 'play 2']));
    expect(events, isNot(contains('video_initialized')));
    await close(tester);
  });

  testWidgets('quality and speed changes are reported once', (tester) async {
    await open(tester);
    final video = tester.widget<VideoPlayer>(find.byType(VideoPlayer).first);

    await video.controller.setPlaybackSpeed(1.5);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
    await settle(tester);
    expect(events.where((e) => e == 'speed_changed'), hasLength(1));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle(tester);

    await tester.tap(find.byTooltip('Settings').first);
    await settle(tester);
    await tester.tap(find.text('Quality'));
    await settle(tester);
    await tester.tap(find.text('360p').last);
    await settle(tester);
    expect(events.where((e) => e == 'quality_changed'), hasLength(1));
    await close(tester);
  });

  testWidgets('a link that never answers ends in Retry on desktop', (
    tester,
  ) async {
    platform.holdLoading = true;
    await open(tester);
    expect(find.text('Retry'), findsNothing);

    await tester.pump(const Duration(seconds: 31));
    await settle(tester);

    expect(find.text('Retry'), findsOneWidget);
    await close(tester);
    expect(platform.alive, isEmpty);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('Back closes an open menu before leaving the page', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(navigatorKey: navigator, home: const Text('home')),
    );
    unawaited(
      navigator.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(
            body: AdaptiveVideoPlayer(
              config: VideoConfig(videoUrl: _url, qualities: _qualities),
            ),
          ),
        ),
      ),
    );
    await settle(tester);
    await settle(tester);
    await tester.tap(find.byTooltip('Settings').first);
    await settle(tester);
    expect(find.text('Quality'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await settle(tester);

    expect(find.text('Quality'), findsNothing);
    expect(find.byType(AdaptiveVideoPlayer), findsOneWidget);

    await tester.binding.handlePopRoute();
    await settle(tester);
    await settle(tester);
    expect(find.byType(AdaptiveVideoPlayer), findsNothing);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('Back closes a menu in fullscreen and stays there', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(850, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AdaptiveVideoPlayer(
            config: VideoConfig(videoUrl: _url, qualities: _qualities),
          ),
        ),
      ),
    );
    await settle(tester);
    await settle(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
    await settle(tester);
    expect(find.byType(NormalFullscreenOverlay), findsOneWidget);
    await tester.tap(find.byTooltip('Settings').first);
    await settle(tester);
    expect(find.text('Quality'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await settle(tester);

    expect(find.text('Quality'), findsNothing);
    expect(find.byType(NormalFullscreenOverlay), findsOneWidget);

    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.byType(NormalFullscreenOverlay), findsNothing);
    expect(find.byType(AdaptiveVideoPlayer), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('a phone shows the viewer count of a live stream', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AdaptiveVideoPlayer(
            config: VideoConfig(
              videoUrl: _url,
              isLive: true,
              viewerCount: '1.2K',
            ),
          ),
        ),
      ),
    );
    await settle(tester);
    await settle(tester);

    expect(find.text('1.2K'), findsOneWidget);
    expect(find.text('LIVE'), findsOneWidget);
    await close(tester);
  });

  testWidgets('a missing file is reported as a loading problem', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AdaptiveVideoPlayer(
            config: VideoConfig(videoUrl: 'https://example.com/missing.mp4'),
          ),
        ),
      ),
    );
    await settle(tester);

    expect(
      find.text(const PlayerTextConfig().videoLoadFailedText),
      findsOneWidget,
    );
    await close(tester);
  });

  testWidgets('fullscreen does not report the video a second time', (
    tester,
  ) async {
    await open(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
    await settle(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle(tester);

    expect(events.where((e) => e == 'video_initialized'), hasLength(1));
    await close(tester);
  });

  testWidgets('leaving while the video loads closes it', (tester) async {
    platform.holdLoading = true;
    await tester.pumpWidget(
      const MaterialApp(
        home: AdaptiveVideoPlayer(
          config: VideoConfig(
            videoUrl: _url,
            playerConfig: YouTubePlayerConfig(
              playback: PlayerPlaybackConfig(autoPlay: true),
            ),
          ),
        ),
      ),
    );

    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    platform.finishLoading();
    await tester.pump(const Duration(seconds: 6));

    expect(platform.alive, isEmpty);
    expect(platform.calls.where((c) => c.startsWith('play')), isEmpty);
  });

  testWidgets('changing the language keeps the video where it was', (
    tester,
  ) async {
    await open(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await settle(tester);

    await open(tester, text: _arabic);

    expect(platform.calls.where((c) => c.startsWith('create')), hasLength(1));
    expect(find.byTooltip('إعدادات المشغل'), findsWidgets);
    await close(tester);
  });
}
