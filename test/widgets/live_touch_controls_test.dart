import 'package:adaptive_video_player/src/normal_video_player/adaptive_controls.dart';
import 'package:adaptive_video_player/src/normal_video_player/utils/video_player_web_safe.dart';
import 'package:adaptive_video_player/src/normal_video_player/widgets/mobile/mobile_player_chrome.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FakeController extends VideoPlayerController {
  _FakeController()
    : super.networkUrl(Uri.parse('https://example.com/live.m3u8')) {
    value = value.copyWith(
      duration: const Duration(days: 365),
      size: const Size(1280, 720),
      isInitialized: true,
      isPlaying: true,
    );
  }

  @override
  Future<void> play() async => value = value.copyWith(isPlaying: true);

  @override
  Future<void> pause() async => value = value.copyWith(isPlaying: false);

  @override
  Future<void> seekTo(Duration position) async =>
      value = value.copyWith(position: position);
}

void main() {
  testWidgets('on a phone live stream only the button pauses and plays', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final controller = _FakeController();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 390,
            height: 220,
            child: BaseAdaptiveVideoPlayer(
              controller: controller,
              isLive: true,
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    Future<void> settle() async {
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
    }

    // Taps on the picture hide and show the controls; the video plays on.
    final picture = tester.getTopLeft(find.byType(BaseAdaptiveVideoPlayer));
    for (var i = 0; i < 2; i++) {
      await tester.tapAt(picture + const Offset(60, 100));
      await settle();
      expect(controller.value.isPlaying, isTrue);
    }

    final button = find.byType(MobilePlayIcon);
    expect(button, findsOneWidget);
    await tester.tap(button);
    await settle();
    expect(controller.value.isPlaying, isFalse);

    await tester.tap(button);
    await settle();
    expect(controller.value.isPlaying, isTrue);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });
}
