import 'package:adaptive_video_player/adaptive_video_player.dart';
import 'package:adaptive_video_player/src/normal_video_player/adaptive_controls.dart';
import 'package:adaptive_video_player/src/normal_video_player/widgets/next_episode_prompt.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
// ignore: depend_on_referenced_packages
import 'package:video_player/video_player.dart';

const _length = Duration(seconds: 60);
const _ten = Duration(seconds: 10);

VideoPlayerController _video({
  Duration position = const Duration(seconds: 45),
  bool playing = true,
}) {
  final controller = VideoPlayerController.networkUrl(
    Uri.parse('https://example.com/a.mp4'),
  );
  controller.value = VideoPlayerValue(
    duration: _length,
    position: position,
    isInitialized: true,
    isPlaying: playing,
  );
  return controller;
}

void main() {
  late int moved;

  setUp(() => moved = 0);

  Future<void> pump(
    WidgetTester tester,
    VideoPlayerController controller, {
    Duration? countdown = _ten,
    Key? key,
  }) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Material(
          child: BaseAdaptiveVideoPlayer(
            key: key,
            controller: controller,
            messages: const PlayerTextConfig.english(),
            playback: PlayerPlaybackConfig(nextEpisodeCountdown: countdown),
            isFullScreen: true,
            onNextEpisode: () => moved++,
          ),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> wait(WidgetTester tester, int seconds) async {
    for (var i = 0; i < seconds * 2; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 6));
  }

  testWidgets('without a countdown it never moves on by itself', (
    tester,
  ) async {
    await pump(tester, _video(), countdown: null);
    await wait(tester, 30);

    expect(moved, 0);
    expect(find.byType(NextEpisodePrompt), findsOneWidget);
    await close(tester);
  });

  testWidgets('it moves on once, when the fill is full', (tester) async {
    await pump(tester, _video());

    await wait(tester, 9);
    expect(moved, 0);

    await wait(tester, 15);
    expect(moved, 1);
    expect(find.byType(NextEpisodePrompt), findsNothing);
    await close(tester);
  });

  testWidgets('a paused video holds the countdown', (tester) async {
    final controller = _video();
    await pump(tester, controller);
    await wait(tester, 6);

    controller.value = controller.value.copyWith(isPlaying: false);
    await wait(tester, 30);
    expect(moved, 0);

    controller.value = controller.value.copyWith(isPlaying: true);
    await wait(tester, 5);
    expect(moved, 1);
    await close(tester);
  });

  testWidgets('an open menu holds it, then it carries on', (tester) async {
    await pump(tester, _video());
    // While the controls are still up.
    await wait(tester, 2);

    await tester.tap(find.byTooltip('Speed').first);
    await wait(tester, 30);
    expect(find.text('1.25x'), findsOneWidget);
    expect(moved, 0);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await wait(tester, 7);
    expect(moved, 0);

    await wait(tester, 2);
    expect(moved, 1);
    await close(tester);
  });

  testWidgets('it carries on when the controls are built again', (
    tester,
  ) async {
    final controller = _video();
    await pump(tester, controller, key: const ValueKey('inline'));
    await wait(tester, 6);

    await pump(tester, controller, key: const ValueKey('fullscreen'));
    await wait(tester, 5);

    expect(moved, 1);
    await close(tester);
  });

  testWidgets('Watch credits cancels it, even at the end', (tester) async {
    final controller = _video();
    await pump(tester, controller);
    await wait(tester, 3);

    await tester.tap(find.text('Watch credits'));
    await wait(tester, 15);
    controller.value = controller.value.copyWith(
      position: _length,
      isPlaying: false,
    );
    await wait(tester, 15);

    expect(moved, 0);
    await close(tester);
  });

  testWidgets('a video that ends first still fills, then moves on', (
    tester,
  ) async {
    final controller = _video(position: const Duration(seconds: 56));
    await pump(tester, controller);
    await wait(tester, 4);

    controller.value = controller.value.copyWith(
      position: _length,
      isPlaying: false,
    );
    await wait(tester, 2);
    expect(moved, 0);
    expect(find.byType(NextEpisodePrompt), findsOneWidget);

    await wait(tester, 5);
    expect(moved, 1);
    await close(tester);
  });

  testWidgets('going back before the card starts it again', (tester) async {
    final controller = _video();
    await pump(tester, controller);
    await wait(tester, 6);

    controller.value = controller.value.copyWith(
      position: const Duration(seconds: 10),
    );
    await wait(tester, 2);
    controller.value = controller.value.copyWith(
      position: const Duration(seconds: 45),
    );
    await wait(tester, 7);

    expect(moved, 0);
    await close(tester);
  });
}
