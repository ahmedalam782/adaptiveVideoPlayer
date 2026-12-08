import 'package:adaptive_video_player/src/normal_video_player/widgets/adaptive_player_settings_sheet.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the settings menu has no row without something to choose', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: AdaptivePlayerSettingsSheet())),
    );

    expect(find.text('Quality (Resolution)'), findsNothing);
    expect(find.text('Subtitles'), findsNothing);
  });
}
