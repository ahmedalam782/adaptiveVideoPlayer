import 'dart:convert';
import 'dart:io';

import 'package:adaptive_video_player/adaptive_video_player.dart';
import 'package:adaptive_video_player/src/normal_video_player/mixins/normal_player_pip_mixin.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:example/screens/cases.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import 'support/fake_video_platform.dart';

/// Opens every example case at phone, tablet and desktop sizes, in English and
/// Arabic, presses what can be pressed, and collects every error.
///
/// YouTube is left out: its player is a web view.

class _FileLoader extends AssetLoader {
  const _FileLoader();

  @override
  Future<Map<String, dynamic>> load(String path, Locale locale) =>
      SynchronousFuture(
        jsonDecode(
              File(
                'assets/translations/${locale.languageCode}.json',
              ).readAsStringSync(),
            )
            as Map<String, dynamic>,
      );
}

const Map<String, Size> _sizes = {
  'small phone 320x568': Size(320, 568),
  'phone 390x844': Size(390, 844),
  'phone landscape 844x390': Size(844, 390),
  'tablet 768x1024': Size(768, 1024),
  'laptop 1280x720': Size(1280, 720),
  'desktop 1920x1080': Size(1920, 1080),
  'narrow window 480x900': Size(480, 900),
};

final Map<String, Widget Function()> _cases = {
  'plain': () => const PlainVideoCase(),
  'options': () => const OptionsCase(),
  'course': () => const CourseCase(),
  'series': () => const SeriesCase(),
  'live': () => const LiveCase(),
  'states': () => const StatesCase(),
  'mini': () => const MiniPlayerCase(),
  'language': () => const LanguageCase(),
  'customize': () => const CustomizeCase(),
  'protection': () => const ProtectionCase(),
  'own link': () => const OwnLinkCase(),
  'watching': () => const WatchFeaturesCase(),
  'controller': () => const ControllerCase(),
  'ads, tv, offline': () => const ExtrasCase(),
  'reels': () => const ReelsCase(),
  'stories': () => const StoriesCase(),
  'sound only': () => const AudioCase(),
  'list and slider': () => const ListCase(),
};

/// Any of the package's players, whichever the page uses.
final Finder _anyPlayer = find.byWidgetPredicate(
  (w) =>
      w is AdaptiveVideoPlayer ||
      w is AdaptiveReelsPlayer ||
      w is AdaptiveStoriesPlayer ||
      w is AdaptiveAudioPlayer ||
      w is AdaptiveVideoPreview,
);

Widget _app(Widget home, String code, TargetPlatform platform) =>
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      assetLoader: const _FileLoader(),
      startLocale: Locale(code),
      fallbackLocale: const Locale('en'),
      saveLocale: false,
      child: Builder(
        builder: (context) => MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData.dark().copyWith(platform: platform),
          locale: context.locale,
          supportedLocales: context.supportedLocales,
          localizationsDelegates: [
            ...context.localizationDelegates,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: home,
        ),
      ),
    );

Future<void> _settle(WidgetTester tester, [int frames = 6]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

/// Everything the viewer can press inside [scope].
List<Element> _pressables(Finder scope) {
  final found = find.descendant(
    of: scope,
    matching: find.byWidgetPredicate(
      (w) =>
          (w is InkResponse && w.onTap != null) ||
          (w is GestureDetector && w.onTap != null && w.child != null),
    ),
  );
  return found.hitTestable(at: Alignment.center).evaluate().toList();
}

String _describe(Element element) {
  final texts = <String>[];
  void visit(Element e) {
    final w = e.widget;
    if (texts.length < 3) {
      if (w is Text && w.data != null) texts.add(w.data!);
      if (w is Icon && w.icon != null) texts.add('icon ${w.icon!.codePoint}');
      if (w is Tooltip && w.message != null) texts.add(w.message!);
      e.visitChildren(visit);
    }
  }

  visit(element);
  final box = element.renderObject! as RenderBox;
  final at = box.localToGlobal(box.size.center(Offset.zero));
  element.visitAncestorElements((a) {
    final w = a.widget;
    if (w is Tooltip && w.message != null) {
      texts.insert(0, w.message!);
      return false;
    }
    return true;
  });
  return '${texts.take(3).join(' / ')} @${at.dx.round()},${at.dy.round()}';
}

void main() {
  final TestWidgetsFlutterBinding binding =
      TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    EasyLocalization.logger.enableBuildModes = [];
    VideoPlayerPlatform.instance = FakeVideoPlatform();
    for (final name in [
      'adaptive_video_player/pip',
      'adaptive_video_player/security',
    ]) {
      binding.defaultBinaryMessenger.setMockMethodCallHandler(
        MethodChannel(name),
        (_) async => null,
      );
    }
  });

  for (final size in _sizes.entries) {
    for (final code in ['en', 'ar']) {
      testWidgets('sweep ${size.key} $code', (tester) async {
        final phone =
            size.value.shortestSide < 600 && !size.key.startsWith('narrow');
        final platform = phone || size.key.startsWith('tablet')
            ? TargetPlatform.android
            : TargetPlatform.windows;
        debugDefaultTargetPlatformOverride = platform;
        tester.view.physicalSize = size.value;
        tester.view.devicePixelRatio = 1;

        final problems = <String>{};
        var where = '';
        final previous = FlutterError.onError;
        FlutterError.onError = (details) {
          // Tests have no network, so pictures cannot load.
          if (details.exception is NetworkImageLoadException) return;
          var text = details.exceptionAsString().split('\n').first;
          final context = details.toString();
          final source = RegExp(
            r'(?:lib|screens)/[\w/]+\.dart:\d+',
          ).firstMatch(context.replaceAll('\\', '/'));
          if (source != null) text = '$text [${source.group(0)}]';
          problems.add('$where: $text');
        };

        try {
          for (final entry in _cases.entries) {
            where = entry.key;
            await tester.pumpWidget(const SizedBox());
            await tester.pumpWidget(_app(entry.value(), code, platform));
            await _settle(tester, 10);

            final player = _anyPlayer;
            if (player.evaluate().isEmpty) {
              problems.add('$where: the player did not appear');
              continue;
            }

            Future<void> reveal() async {
              final mouse = await tester.createGesture(
                kind: PointerDeviceKind.mouse,
              );
              await mouse.addPointer(location: Offset.zero);
              await mouse.moveTo(tester.getCenter(player.first));
              await tester.pump(const Duration(milliseconds: 100));
              await mouse.removePointer();
              if (platform == TargetPlatform.android) {
                await tester.tapAt(
                  tester.getTopLeft(player.first) + const Offset(30, 70),
                );
              }
              await _settle(tester, 4);
            }

            // Press each control once, from a fresh page each time.
            await reveal();
            final count = _pressables(player.first).length;
            for (var i = 0; i < count && i < 24; i++) {
              await tester.pumpWidget(const SizedBox());
              await tester.pumpWidget(_app(entry.value(), code, platform));
              await _settle(tester, 8);
              if (player.evaluate().isEmpty) {
                problems.add('$where: the page after this press has no player');
                break;
              }
              await reveal();
              final list = _pressables(player.first);
              if (i >= list.length) break;
              final label = _describe(list[i]);
              where = '${entry.key} > $label';
              final box = list[i].renderObject! as RenderBox;
              await tester.tapAt(
                box.localToGlobal(box.size.center(Offset.zero)),
              );
              await _settle(tester);
              // A second level: whatever the first press opened.
              await tester.sendKeyEvent(LogicalKeyboardKey.escape);
              await _settle(tester);
            }

            // Keys and gestures.
            where = '${entry.key} > keys';
            await tester.pumpWidget(const SizedBox());
            await tester.pumpWidget(_app(entry.value(), code, platform));
            await _settle(tester, 8);
            for (final key in [
              LogicalKeyboardKey.space,
              LogicalKeyboardKey.arrowRight,
              LogicalKeyboardKey.arrowLeft,
              LogicalKeyboardKey.arrowUp,
              LogicalKeyboardKey.arrowDown,
              LogicalKeyboardKey.keyM,
              LogicalKeyboardKey.keyF,
              LogicalKeyboardKey.escape,
            ]) {
              await tester.sendKeyEvent(key);
              await _settle(tester, 3);
            }
            if (player.evaluate().isNotEmpty) {
              where = '${entry.key} > gestures';
              final rect = tester.getRect(player.first);
              final side = Offset(rect.left + rect.width * .85, rect.center.dy);
              await tester.tapAt(side);
              await tester.pump(const Duration(milliseconds: 60));
              await tester.tapAt(side);
              await _settle(tester);
              await tester.longPressAt(rect.center);
              await _settle(tester);
              await tester.dragFrom(rect.center, const Offset(0, -60));
              await _settle(tester);
            }

            // Leaving the page while playing must not throw.
            where = '${entry.key} > leave';
            await tester.pumpWidget(const SizedBox());
            await tester.pump(const Duration(seconds: 6));
            // A mini player is meant to outlive its page. Close it, then
            // nothing may be left running.
            NormalPlayerPipMixin.disposeBackgroundMiniPlayer();
            await tester.pump(const Duration(seconds: 1));
            final fake = VideoPlayerPlatform.instance as FakeVideoPlatform;
            if (fake.alive.isNotEmpty) {
              problems.add('$where: ${fake.alive.length} players never closed');
            }
          }
        } finally {
          FlutterError.onError = previous;
          debugDefaultTargetPlatformOverride = null;
          tester.view.reset();
        }
        Object? pending = tester.takeException();
        while (pending != null) {
          problems.add('late: $pending');
          pending = tester.takeException();
        }
        expect(problems, isEmpty, reason: '\n${problems.join('\n')}\n');
      });
    }
  }
}
