import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

bool get _isPhoneOs =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

/// Hides the system bars and turns a phone sideways.
Future<void> applyFullscreenSystemUi() async {
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  // One landscape direction on a phone. Listing both makes iOS rotate, then
  // rotate again.
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    if (!_isPhoneOs) ...[
      DeviceOrientation.landscapeRight,
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ],
  ]);
  if (defaultTargetPlatform == TargetPlatform.iOS && !kIsWeb) {
    try {
      await const MethodChannel('adaptive_video_player/security')
          .invokeMethod<bool>('forceLandscape');
    } catch (_) {}
  }
}

/// Puts the orientations and system bars back.
Future<void> restoreSystemUi() async {
  // One restore on a phone. A portrait lock followed by every orientation
  // turns the phone twice.
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    if (_isPhoneOs) ...[
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ],
  ]);
  await SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.manual,
    overlays: SystemUiOverlay.values,
  );
}

/// Like [restoreSystemUi], but on a phone it first turns the screen back to
/// portrait, then lets every orientation in again. Used where the screen was
/// staying sideways after leaving fullscreen.
Future<void> restoreSystemUiToPortrait() async {
  if (!_isPhoneOs) return restoreSystemUi();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.manual,
    overlays: SystemUiOverlay.values,
  );
  if (defaultTargetPlatform == TargetPlatform.iOS) {
    try {
      await const MethodChannel('adaptive_video_player/security')
          .invokeMethod<bool>('forcePortrait');
    } catch (_) {}
  }
  await Future<void>.delayed(const Duration(milliseconds: 350));
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
}
