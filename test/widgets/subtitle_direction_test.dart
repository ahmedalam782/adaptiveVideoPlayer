import 'package:adaptive_video_player/src/normal_video_player/widgets/adaptive_duration_display.dart';
import 'package:adaptive_video_player/src/normal_video_player/widgets/adaptive_subtitle_layer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<TextDirection?> directionOf(
    WidgetTester tester,
    String line,
    TextDirection app,
  ) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: app,
        child: Stack(
          children: [
            AdaptiveSubtitleLayer(
              subtitleText: line,
              showControls: false,
              controlsVisible: false,
              isFullScreen: false,
            ),
          ],
        ),
      ),
    );
    return tester.widget<Text>(find.text(line)).textDirection;
  }

  testWidgets('a subtitle line reads in its own direction', (tester) async {
    expect(
      await directionOf(tester, '- Hello there.', TextDirection.rtl),
      TextDirection.ltr,
    );
    expect(
      await directionOf(tester, 'مرحبا بيك.', TextDirection.ltr),
      TextDirection.rtl,
    );
    // Nothing to go by: the app decides.
    expect(await directionOf(tester, '...', TextDirection.rtl), isNull);
  });

  testWidgets('the time reads position first in Arabic', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.rtl,
        child: Center(
          child: AdaptiveDurationDisplay(
            position: Duration(seconds: 5),
            duration: Duration(seconds: 90),
            isWide: false,
          ),
        ),
      ),
    );
    expect(
      tester.getCenter(find.text('00:05')).dx,
      lessThan(tester.getCenter(find.text('01:30')).dx),
    );
  });
}
