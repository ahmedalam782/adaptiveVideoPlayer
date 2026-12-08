import 'package:adaptive_video_player/src/normal_video_player/widgets/adaptive_subtitle_layer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<double?> fontSizeOf(
    WidgetTester tester, {
    bool compact = false,
    bool tiny = false,
  }) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Stack(
          children: [
            AdaptiveSubtitleLayer(
              subtitleText: 'Hello there.',
              showControls: compact,
              controlsVisible: compact,
              isFullScreen: false,
              compact: compact,
              tiny: tiny,
            ),
          ],
        ),
      ),
    );
    return tester.widget<Text>(find.text('Hello there.')).style?.fontSize;
  }

  testWidgets('subtitles shrink with a small player', (tester) async {
    expect(await fontSizeOf(tester), 16);
    expect(await fontSizeOf(tester, compact: true), 12);
    expect(await fontSizeOf(tester, tiny: true), 9);
  });
}
