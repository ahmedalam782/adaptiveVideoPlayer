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
