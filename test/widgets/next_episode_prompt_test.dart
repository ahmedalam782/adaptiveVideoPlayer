import 'dart:convert';
import 'dart:io';

import 'package:adaptive_video_player/adaptive_video_player.dart';
import 'package:adaptive_video_player/src/normal_video_player/adaptive_controls.dart';
import 'package:adaptive_video_player/src/normal_video_player/utils/subtitle_parser.dart';
import 'package:adaptive_video_player/src/normal_video_player/widgets/next_episode_prompt.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
// ignore: depend_on_referenced_packages
import 'package:video_player/video_player.dart';

VideoPlayerController _nearTheEnd() {
  final controller = VideoPlayerController.networkUrl(
    Uri.parse('https://example.com/a.mp4'),
  );
  controller.value = const VideoPlayerValue(
    duration: Duration(seconds: 60),
    position: Duration(seconds: 50),
    isInitialized: true,
  );
  return controller;
}

Future<void> _pump(
  WidgetTester tester, {
  required Size window,
  Size? player,
  VideoPlayerController? controller,
  PlayerTextConfig messages = const PlayerTextConfig.english(),
  PlayerVisibilityConfig? visibility,
  List<SubtitleItem>? subtitles,
  bool isLive = false,
}) async {
  tester.view.physicalSize = window;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final size = player ?? window;

  await tester.pumpWidget(
    MaterialApp(
      home: Material(
        child: Center(
          child: SizedBox(
            width: size.width,
            height: size.height,
            child: BaseAdaptiveVideoPlayer(
              controller: controller ?? _nearTheEnd(),
              messages: messages,
              visibility: visibility,
              parsedSubtitles: subtitles,
              isLive: isLive,
              isFullScreen: true,
              onNextEpisode: () {},
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 6));
}

const _desktop = Size(1400, 900);
const _phone = Size(390, 800);
const _shortPhonePlayer = Size(390, 220);

void main() {
  testWidgets('desktop: bottom right in English, next on the outer edge', (
    tester,
  ) async {
    await _pump(tester, window: _desktop);

    final card = tester.getRect(find.byType(NextEpisodePrompt));
    expect(card.right, closeTo(1380, 1));
    expect(card.bottom, greaterThan(700));
    expect(
      tester.getCenter(find.text('Next Episode')).dx,
      greaterThan(tester.getCenter(find.text('Watch credits')).dx),
    );
    await _close(tester);
  });

  testWidgets('desktop: bottom left in Arabic, next on the outer edge', (
    tester,
  ) async {
    await _pump(
      tester,
      window: _desktop,
      messages: const PlayerTextConfig.arabic(),
    );

    final card = tester.getRect(find.byType(NextEpisodePrompt));
    expect(card.left, closeTo(20, 1));
    expect(
      tester.getCenter(find.text('الحلقة التالية')).dx,
      lessThan(tester.getCenter(find.text('مشاهدة الشارة')).dx),
    );
    await _close(tester);
  });

  testWidgets('it drops towards the corner when the controls hide', (
    tester,
  ) async {
    final controller = _nearTheEnd();
    controller.value = controller.value.copyWith(isPlaying: true);
    await _pump(tester, window: _desktop, controller: controller);
    final withControls = tester.getRect(find.byType(NextEpisodePrompt)).bottom;

    await tester.pump(const Duration(seconds: 6));
    await tester.pump(const Duration(milliseconds: 300));
    final alone = tester.getRect(find.byType(NextEpisodePrompt)).bottom;

    expect(alone, greaterThan(withControls));
    expect(alone, closeTo(880, 1));
    await _close(tester);
  });

  testWidgets('short phone player: low, above the bar, not mid-picture', (
    tester,
  ) async {
    await _pump(tester, window: _phone, player: _shortPhonePlayer);

    final player = tester.getRect(find.byType(BaseAdaptiveVideoPlayer));
    final card = tester.getRect(find.byType(NextEpisodePrompt));
    expect(player.bottom - card.bottom, closeTo(56, 1));
    expect(card.top, greaterThan(player.center.dy));
    expect(tester.takeException(), isNull);
    await _close(tester);
  });

  testWidgets('hidden in a small window, when live, and when switched off', (
    tester,
  ) async {
    await _pump(tester, window: _desktop, player: const Size(280, 160));
    expect(find.byType(NextEpisodePrompt), findsNothing);

    await _pump(tester, window: _desktop, isLive: true);
    expect(find.byType(NextEpisodePrompt), findsNothing);

    await _pump(
      tester,
      window: _desktop,
      visibility: const PlayerVisibilityConfig(showNextEpisodePrompt: false),
    );
    expect(find.byType(NextEpisodePrompt), findsNothing);
    await _close(tester);
  });

  testWidgets('dismissed stays dismissed when the controls are rebuilt', (
    tester,
  ) async {
    final controller = _nearTheEnd();
    await _pump(tester, window: _desktop, controller: controller);
    await tester.tap(find.text('Watch credits'));
    await tester.pump();
    expect(find.byType(NextEpisodePrompt), findsNothing);

    // As when fullscreen opens.
    await tester.pumpWidget(const SizedBox());
    await _pump(tester, window: _desktop, controller: controller);
    expect(find.byType(NextEpisodePrompt), findsNothing);
    await _close(tester);
  });

  testWidgets('subtitles sit above the card', (tester) async {
    await _pump(
      tester,
      window: _desktop,
      subtitles: [
        SubtitleItem(
          start: Duration.zero,
          end: const Duration(seconds: 60),
          text: 'A line',
        ),
      ],
    );

    expect(
      tester.getRect(find.text('A line')).bottom,
      lessThan(tester.getRect(find.byType(NextEpisodePrompt)).top),
    );
    await _close(tester);
  });

  testWidgets('the developer can change the credits label', (tester) async {
    await _pump(
      tester,
      window: _desktop,
      messages: const PlayerTextConfig(watchCreditsText: 'Stay'),
    );
    expect(find.text('Stay'), findsOneWidget);
    await _close(tester);
  });

  group('built-in Arabic', () {
    Future<PlayerTextConfig> resolve(
      WidgetTester tester,
      PlayerTextConfig config, {
      Locale locale = const Locale('en'),
      TextDirection? direction,
    }) async {
      late PlayerTextConfig resolved;
      Widget probe = Builder(
        builder: (context) {
          resolved = config.resolveFor(context);
          return const SizedBox();
        },
      );
      if (direction != null) {
        probe = Directionality(textDirection: direction, child: probe);
      }
      await tester.pumpWidget(
        Localizations(
          locale: locale,
          delegates: const [DefaultWidgetsLocalizations.delegate],
          child: probe,
        ),
      );
      return resolved;
    }

    testWidgets('an Arabic app sees no English labels', (tester) async {
      final texts = await resolve(
        tester,
        const PlayerTextConfig(languageCode: 'ar'),
      );
      final english = const PlayerTextConfig().toMap();
      final left = texts
          .toMap()
          .entries
          .where((e) => e.value == english[e.key] && e.key != 'speed_2x')
          .map((e) => e.key);
      expect(left, isEmpty);
      expect(texts.textDirection, TextDirection.rtl);
    });

    testWidgets('a text you set is kept', (tester) async {
      final texts = await resolve(
        tester,
        const PlayerTextConfig(languageCode: 'ar', retryText: 'جرّب تاني'),
      );
      expect(texts.retryText, 'جرّب تاني');
      expect(texts.nextEpisodeText, 'الحلقة التالية');
    });

    testWidgets('english() keeps English in an Arabic app', (tester) async {
      final texts = await resolve(
        tester,
        const PlayerTextConfig.english(),
        locale: const Locale('ar'),
        direction: TextDirection.rtl,
      );
      expect(texts.nextEpisodeText, 'Next Episode');
    });

    testWidgets('English stays English', (tester) async {
      final texts = await resolve(tester, const PlayerTextConfig());
      expect(texts.nextEpisodeText, 'Next Episode');
    });

    testWidgets('another right-to-left language is not given Arabic', (
      tester,
    ) async {
      final texts = await resolve(
        tester,
        const PlayerTextConfig(languageCode: 'he'),
        direction: TextDirection.rtl,
      );
      expect(texts.nextEpisodeText, 'Next Episode');
    });
  });

  test('every translation key round-trips and is in the example files', () {
    final keys = PlayerTextConfig.defaultTranslationKeys.keys.toSet();
    expect(const PlayerTextConfig().toMap().keys.toSet(), keys);

    final marked = {for (final key in keys) key: 'x-$key'};
    expect(PlayerTextConfig.fromMap(marked).toMap(), marked);
    expect(PlayerTextConfig.tr((key) => 'x-$key').toMap(), marked);
    expect(
      PlayerTextConfig.dynamic(translate: (key, _) => 'x-$key').toMap(),
      marked,
    );

    for (final code in ['ar', 'de', 'en', 'es', 'fr', 'tr']) {
      final file = File('example/assets/translations/$code.json');
      final have = (jsonDecode(file.readAsStringSync()) as Map).keys.toSet();
      expect(keys.difference(have), isEmpty, reason: '$code.json');
    }
  });
}
