import 'dart:ui' show AppLifecycleState;

import 'package:adaptive_video_player/src/core/utils/player_rules.dart';
import 'package:flutter/foundation.dart' show TargetPlatform;
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('YouTube Picture-in-Picture on lifecycle changes', () {
    test('Android never asks: rotating into fullscreen is inactive', () {
      for (final state in AppLifecycleState.values) {
        expect(
          youTubeStartsPipOnLifecycle(state, TargetPlatform.android),
          isFalse,
          reason: state.name,
        );
      }
    });

    test('iOS asks when the app goes away, as before', () {
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        expect(
          youTubeStartsPipOnLifecycle(state, TargetPlatform.iOS),
          isTrue,
          reason: state.name,
        );
      }
      for (final state in [
        AppLifecycleState.resumed,
        AppLifecycleState.detached,
      ]) {
        expect(
          youTubeStartsPipOnLifecycle(state, TargetPlatform.iOS),
          isFalse,
          reason: state.name,
        );
      }
    });
  });
}
