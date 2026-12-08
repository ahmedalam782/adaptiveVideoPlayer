import 'package:adaptive_video_player/src/normal_video_player/adaptive_controls.dart';
import 'package:adaptive_video_player/src/normal_video_player/utils/subtitle_parser.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
// ignore: depend_on_referenced_packages
import 'package:video_player/video_player.dart';

void main() {
  List<SubtitleItem> line(String text) => [
    SubtitleItem(
      start: const Duration(seconds: 1),
      end: const Duration(seconds: 9),
      text: text,
    ),
  ];

  testWidgets('a paused video shows its subtitle line', (tester) async {
    final controller = VideoPlayerController.networkUrl(
      Uri.parse('https://example.com/a.mp4'),
    );
    controller.value = const VideoPlayerValue(
      duration: Duration(seconds: 60),
      position: Duration(seconds: 5),
      isInitialized: true,
    );

    Widget player(List<SubtitleItem> subtitles) => MaterialApp(
      home: Material(
        child: BaseAdaptiveVideoPlayer(
          controller: controller,
          parsedSubtitles: subtitles,
        ),
      ),
    );

    // As when fullscreen opens over a paused video.
    await tester.pumpWidget(player(line('Hello')));
    await tester.pump();
    expect(find.text('Hello'), findsOneWidget);

    // As when another subtitle language is picked while paused.
    await tester.pumpWidget(player(line('Bonjour')));
    await tester.pump();
    expect(find.text('Hello'), findsNothing);
    expect(find.text('Bonjour'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 6));
  });
}
