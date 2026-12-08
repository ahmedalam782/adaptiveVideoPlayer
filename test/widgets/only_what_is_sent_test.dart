import 'package:adaptive_video_player/src/core/utils/player_rules.dart';
import 'package:adaptive_video_player/src/normal_video_player/adaptive_controls.dart';
import 'package:adaptive_video_player/src/normal_video_player/models/video_episode.dart';
import 'package:adaptive_video_player/src/normal_video_player/models/video_quality.dart';
import 'package:adaptive_video_player/src/normal_video_player/utils/video_player_web_safe.dart';
import 'package:adaptive_video_player/src/normal_video_player/widgets/mobile/mobile_controls_surface.dart';
import 'package:adaptive_video_player/src/youtube_player/models/youtube_player_config.dart';
import 'package:adaptive_video_player/src/youtube_player/utils/youtube_event_reporter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const first = VideoEpisode(id: '1', number: 1, title: 'One');
  const second = VideoEpisode(id: '2', number: 2, title: 'Two');

  group('Shared rules', () {
    test('next stops at the last episode', () {
      expect(nextEpisodeAfter(null, null), isNull);
      expect(nextEpisodeAfter(const [], null), isNull);
      expect(nextEpisodeAfter(const [first, second], null), first);
      expect(nextEpisodeAfter(const [first, second], first), second);
      expect(nextEpisodeAfter(const [first, second], second), isNull);
    });

    test('qualities do not turn a live video off', () {
      const plain = VideoQuality(title: '720p', url: 'a');
      const live = VideoQuality(title: 'Live', url: 'b', isLive: true);
      expect(isLiveSource(true, plain), isTrue);
      expect(isLiveSource(false, live), isTrue);
      expect(isLiveSource(false, plain), isFalse);
      expect(isLiveSource(false, null), isFalse);
    });

    test('events carry no duration for a source without a length', () {
      const length = Duration(seconds: 90);
      expect(eventDurationSeconds(length, isLive: false), 90);
      expect(eventDurationSeconds(length, isLive: true), isNull);
      expect(
        eventDurationSeconds(const Duration(seconds: -1), isLive: false),
        isNull,
      );
    });
  });

  test('YouTube events go out once per change', () {
    final events = <String>[];
    final reporter = YouTubeEventReporter((event, _) => events.add(event));

    reporter.ready(duration: 60);
    reporter.ready(duration: 60);
    reporter.state(2); // cued and paused before any play
    reporter.state(3); // buffering
    reporter.state(1);
    reporter.state(3);
    reporter.state(1);
    reporter.state(2);
    reporter.state(2);
    reporter.state(1);
    reporter.state(0);

    expect(events, [
      'video_initialized',
      'video_played',
      'video_paused',
      'video_played',
      'video_ended',
    ]);
  });

  group('Controls show only what is sent', () {
    late VideoPlayerController controller;

    setUp(() {
      controller = VideoPlayerController.networkUrl(
        Uri.parse('https://example.com/video.mp4'),
      );
    });

    tearDown(() => controller.dispose());

    Future<void> pump(
      WidgetTester tester, {
      bool isLive = false,
      bool isFullScreen = false,
      Size size = const Size(1100, 620),
      String? title,
      VoidCallback? onNextEpisode,
    }) async {
      // The layout tier is chosen from the window, so resize the view itself.
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BaseAdaptiveVideoPlayer(
              controller: controller,
              isFullScreen: isFullScreen,
              isLive: isLive,
              title: title,
              onNextEpisode: onNextEpisode,
              styling: const PlayerStyleConfig(),
              visibility: const PlayerVisibilityConfig(),
              onEnterFullscreen: () {},
              onExitFullscreen: () {},
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }

    // Lets the hide timer finish before the test ends.
    Future<void> settle(WidgetTester tester) =>
        tester.pump(const Duration(seconds: 5));

    testWidgets('no next button without somewhere to go', (tester) async {
      await pump(tester);
      expect(find.byIcon(Icons.skip_next_rounded), findsNothing);
      await settle(tester);
    });

    testWidgets('a next button when the app sends the callback', (
      tester,
    ) async {
      await pump(tester, onNextEpisode: () {});
      expect(find.byIcon(Icons.skip_next_rounded), findsOneWidget);
      await settle(tester);
    });

    testWidgets('the title appears once', (tester) async {
      await pump(tester, title: 'Only once');
      expect(find.text('Only once'), findsOneWidget);
      await settle(tester);
    });

    testWidgets('the title appears once in fullscreen', (tester) async {
      await pump(tester, title: 'Only once', isFullScreen: true);
      expect(find.text('Only once'), findsOneWidget);
      await settle(tester);
    });

    testWidgets('the phone layout follows the same rules', (tester) async {
      const phone = Size(390, 700);
      await pump(tester, size: phone);
      expect(find.byType(MobileControlsSurface), findsOneWidget);
      expect(find.byIcon(Icons.skip_next_rounded), findsNothing);
      expect(find.text('1x'), findsOneWidget);

      await pump(tester, size: phone, isLive: true);
      expect(find.text('1x'), findsNothing);
      await settle(tester);
    });

    testWidgets('a live video has no speed chip', (tester) async {
      await pump(tester);
      expect(find.text('1x'), findsOneWidget);
      await pump(tester, isLive: true);
      expect(find.text('1x'), findsNothing);
      await settle(tester);
    });
  });
}
