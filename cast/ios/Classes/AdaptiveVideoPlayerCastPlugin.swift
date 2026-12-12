import AVKit
import Flutter
import UIKit

/// Opens the system AirPlay sheet. Apple gives apps no list of AirPlay
/// devices, only this sheet; once the viewer picks a TV, iOS sends the playing
/// video there.
public class AdaptiveVideoPlayerCastPlugin: NSObject, FlutterPlugin, AVRoutePickerViewDelegate {
  private var picker: AVRoutePickerView?

  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "adaptive_video_player_cast/airplay",
      binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(AdaptiveVideoPlayerCastPlugin(), channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard call.method == "showRoutePicker" else {
      result(FlutterMethodNotImplemented)
      return
    }
    DispatchQueue.main.async {
      guard let window = Self.keyWindow() else {
        result(FlutterError(code: "no_window", message: "No window to show the AirPlay sheet.", details: nil))
        return
      }
      self.picker?.removeFromSuperview()

      // The sheet opens from the picker's own button, so put a picker on screen
      // (invisible) and press that button. It leaves when the sheet closes.
      let picker = AVRoutePickerView(frame: CGRect(x: 0, y: 0, width: 44, height: 44))
      picker.alpha = 0.01
      picker.delegate = self
      window.addSubview(picker)
      self.picker = picker

      guard let button = picker.subviews.compactMap({ $0 as? UIButton }).first else {
        picker.removeFromSuperview()
        self.picker = nil
        result(FlutterError(code: "no_button", message: "The AirPlay picker has no button.", details: nil))
        return
      }
      button.sendActions(for: .touchUpInside)
      result(nil)

      // If iOS never reports the sheet closing, do not leave the view behind.
      DispatchQueue.main.asyncAfter(deadline: .now() + 120) { [weak self, weak picker] in
        guard let picker = picker, self?.picker === picker else { return }
        picker.removeFromSuperview()
        self?.picker = nil
      }
    }
  }

  public func routePickerViewDidEndPresentingRoutes(_ routePickerView: AVRoutePickerView) {
    routePickerView.removeFromSuperview()
    if picker === routePickerView { picker = nil }
  }

  private static func keyWindow() -> UIWindow? {
    UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .flatMap { $0.windows }
      .first { $0.isKeyWindow }
  }
}
