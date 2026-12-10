import 'dart:developer';
import 'dart:ffi';
import 'dart:io';
import 'dart:ui' show Rect;

import 'package:ffi/ffi.dart';

import 'win32_window_ffi.dart';

const int _wsExLayered = 0x00080000;
const int _wsExTransparent = 0x00000020;
const int _wsExToolWindow = 0x00000080;
const int _wsExNoActivate = 0x08000000;
const int _lwaAlpha = 0x2;

/// Black-in-captures overlays over the video rectangles only.
///
/// Each overlay is a click-through, nearly transparent window owned by the
/// app window. Windows draws a window with display affinity as black in
/// screenshots and recordings, so only the video turns black.
class Win32RegionProtection {
  Win32RegionProtection._();

  static final List<int> _overlays = <int>[];

  /// [rects] are in physical pixels relative to the app window's client area.
  static void setRegions(List<Rect> rects) {
    if (!Platform.isWindows) return;
    try {
      final user32 = getUser32();
      if (user32 == null) return;
      final owner = findFlutterWindow(user32);
      if (owner == 0) return;

      final clientToScreen = user32
          .lookupFunction<
            Int32 Function(IntPtr, Pointer<POINT>),
            int Function(int, Pointer<POINT>)
          >('ClientToScreen');
      final origin = calloc<POINT>();
      clientToScreen(owner, origin);
      final ox = origin.ref.x;
      final oy = origin.ref.y;
      calloc.free(origin);

      while (_overlays.length > rects.length) {
        _destroy(user32, _overlays.removeLast());
      }
      while (_overlays.length < rects.length) {
        final hwnd = _create(user32, owner);
        if (hwnd == 0) break;
        _overlays.add(hwnd);
      }

      final setPos = user32
          .lookupFunction<
            Int32 Function(IntPtr, IntPtr, Int32, Int32, Int32, Int32, Uint32),
            int Function(int, int, int, int, int, int, int)
          >('SetWindowPos');
      for (var i = 0; i < _overlays.length; i++) {
        final r = rects[i];
        setPos(
          _overlays[i],
          hwndTop,
          ox + r.left.round(),
          oy + r.top.round(),
          r.width.round().clamp(1, 20000),
          r.height.round().clamp(1, 20000),
          swpNoActivate | swpShowWindow,
        );
      }
    } catch (e) {
      log('Win32RegionProtection error: $e');
    }
  }

  static int _create(DynamicLibrary user32, int owner) {
    final create = user32
        .lookupFunction<
          IntPtr Function(
            Uint32,
            Pointer<Utf16>,
            Pointer<Utf16>,
            Uint32,
            Int32,
            Int32,
            Int32,
            Int32,
            IntPtr,
            IntPtr,
            IntPtr,
            Pointer<Void>,
          ),
          int Function(
            int,
            Pointer<Utf16>,
            Pointer<Utf16>,
            int,
            int,
            int,
            int,
            int,
            int,
            int,
            int,
            Pointer<Void>,
          )
        >('CreateWindowExW');
    final cls = 'STATIC'.toNativeUtf16();
    final title = ''.toNativeUtf16();
    final hwnd = create(
      _wsExLayered | _wsExTransparent | _wsExToolWindow | _wsExNoActivate,
      cls,
      title,
      wsPopup,
      0,
      0,
      1,
      1,
      owner,
      0,
      0,
      nullptr,
    );
    calloc.free(cls);
    calloc.free(title);
    if (hwnd == 0) return 0;
    final setAlpha = user32
        .lookupFunction<
          Int32 Function(IntPtr, Uint32, Uint8, Uint32),
          int Function(int, int, int, int)
        >('SetLayeredWindowAttributes');
    setAlpha(hwnd, 0, 1, _lwaAlpha);
    setDisplayAffinity(user32, hwnd, wdaMonitor);
    return hwnd;
  }

  static void _destroy(DynamicLibrary user32, int hwnd) {
    try {
      user32.lookupFunction<Int32 Function(IntPtr), int Function(int)>(
        'DestroyWindow',
      )(hwnd);
    } catch (_) {}
  }

  static void clear() {
    if (!Platform.isWindows || _overlays.isEmpty) return;
    final user32 = getUser32();
    if (user32 == null) return;
    for (final h in _overlays) {
      _destroy(user32, h);
    }
    _overlays.clear();
  }
}
