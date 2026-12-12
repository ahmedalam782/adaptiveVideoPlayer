import 'package:flutter/services.dart';

/// Opens the system AirPlay sheet (iOS only).
///
/// Apple does not give apps the list of AirPlay devices, only this sheet. When
/// the viewer picks a TV in it, iOS sends the playing video there by itself.
class AirPlayPicker {
  static const _channel = MethodChannel('adaptive_video_player_cast/airplay');

  /// Shows the sheet. Does nothing where there is no AirPlay.
  Future<void> show() async {
    try {
      await _channel.invokeMethod<void>('showRoutePicker');
    } on MissingPluginException {
      // Not iOS.
    } on PlatformException {
      // The sheet could not open; the viewer can use Control Center.
    }
  }
}
