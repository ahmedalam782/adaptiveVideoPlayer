import 'dart:async';
import 'dart:developer';
import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:flutter/scheduler.dart';

// Win32 FFI Structs
final class RECT extends Struct {
  @Int32()
  external int left;
  @Int32()
  external int top;
  @Int32()
  external int right;
  @Int32()
  external int bottom;
}

final class POINT extends Struct {
  @Int32()
  external int x;
  @Int32()
  external int y;
}

final class WINDOWPLACEMENT extends Struct {
  @Uint32()
  external int length;
  @Uint32()
  external int flags;
  @Uint32()
  external int showCmd;
  external POINT ptMinPosition;
  external POINT ptMaxPosition;
  external RECT rcNormalPosition;
}

final class MONITORINFO extends Struct {
  @Uint32()
  external int cbSize;
  external RECT rcMonitor;
  external RECT rcWork;
  @Uint32()
  external int dwFlags;
}

// Win32 Constants
const int gwlStyle = -16;
const int wsOverlappedWindow = 0x00CF0000;
const int wsPopup = 0x80000000;
const int wsVisible = 0x10000000;
const int swpNoOwnerZOrder = 0x0200;
const int swpFrameChanged = 0x0020;
const int swpNoMove = 0x0002;
const int swpNoSize = 0x0001;
const int swpNoZOrder = 0x0004;
const int hwndTop = 0;
const int hwndTopMost = -1;
const int hwndNoTopMost = -2;
const int monitorDefaultToPrimary = 1;
const int gaRoot = 2;
const int wdaNone = 0x00000000;
const int wdaMonitor = 0x00000001;
const int wdaExcludeFromCapture = 0x00000011;
const int wsMaximize = 0x01000000;
const int wsMinimize = 0x20000000;
const int wsCaption = 0x00C00000;
const int wsThickFrame = 0x00040000;
const int swpShowWindow = 0x0040;
const int swpNoActivate = 0x0010;
const int swRestore = 9;
const int swShowNormal = 1;
const int swShowNoActivate = 4;

DynamicLibrary? _user32;

DynamicLibrary? getUser32() {
  if (!Platform.isWindows) return null;
  _user32 ??= DynamicLibrary.open('user32.dll');
  return _user32;
}

int _cachedFlutterHwnd = 0;

int findFlutterWindow(DynamicLibrary user32) {
  if (_cachedFlutterHwnd != 0) {
    try {
      final isWindow = user32
          .lookupFunction<Int32 Function(IntPtr), int Function(int)>(
            'IsWindow',
          );
      if (isWindow(_cachedFlutterHwnd) != 0) {
        return _cachedFlutterHwnd;
      }
    } catch (_) {}
    _cachedFlutterHwnd = 0;
  }

  // Only ever touch a window of this process. Fullscreen and PiP resize it, so
  // falling back to whatever is in front would move another app's window.
  final kernel32 = DynamicLibrary.open('kernel32.dll');
  final myPid = kernel32.lookupFunction<Uint32 Function(), int Function()>(
    'GetCurrentProcessId',
  )();
  final getWindowThreadProcessId = user32
      .lookupFunction<
        Uint32 Function(IntPtr, Pointer<Uint32>),
        int Function(int, Pointer<Uint32>)
      >('GetWindowThreadProcessId');
  bool isOurs(int window) {
    final pidPtr = calloc<Uint32>();
    getWindowThreadProcessId(window, pidPtr);
    final ours = pidPtr.value == myPid;
    calloc.free(pidPtr);
    return ours;
  }

  // 1. Look for top-level FLUTTER_RUNNER_WIN32_WINDOW belonging to current process
  try {
    final findWindowEx = user32
        .lookupFunction<
          IntPtr Function(IntPtr, IntPtr, Pointer<Utf16>, Pointer<Utf16>),
          int Function(int, int, Pointer<Utf16>, Pointer<Utf16>)
        >('FindWindowExW');
    final classNamePtr = 'FLUTTER_RUNNER_WIN32_WINDOW'.toNativeUtf16();

    int current = 0;
    while (true) {
      current = findWindowEx(0, current, classNamePtr, nullptr);
      if (current == 0) break;
      if (isOurs(current)) {
        _cachedFlutterHwnd = current;
        break;
      }
    }

    calloc.free(classNamePtr);

    if (_cachedFlutterHwnd != 0) {
      return _cachedFlutterHwnd;
    }
  } catch (e) {
    log('Error searching for FLUTTER_RUNNER_WIN32_WINDOW: $e');
  }

  // 2. A runner with its own window class: the active or foreground window,
  // if it is ours.
  final getAncestor = user32
      .lookupFunction<IntPtr Function(IntPtr, Uint32), int Function(int, int)>(
        'GetAncestor',
      );
  for (final name in ['GetActiveWindow', 'GetForegroundWindow']) {
    final hwnd = user32.lookupFunction<IntPtr Function(), int Function()>(
      name,
    )();
    if (hwnd == 0) continue;
    final root = getAncestor(hwnd, gaRoot);
    final window = root != 0 ? root : hwnd;
    if (isOurs(window)) return window;
  }
  return 0;
}

/// The screen and work area of the monitor that holds [hwnd].
/// The caller frees the result with `calloc.free`.
Pointer<MONITORINFO> monitorInfoOf(DynamicLibrary user32, int hwnd) {
  final monitorFromWindow = user32
      .lookupFunction<IntPtr Function(IntPtr, Uint32), int Function(int, int)>(
        'MonitorFromWindow',
      );
  final getMonitorInfo = user32
      .lookupFunction<
        Int32 Function(IntPtr, Pointer<MONITORINFO>),
        int Function(int, Pointer<MONITORINFO>)
      >('GetMonitorInfoW');
  final info = calloc<MONITORINFO>();
  info.ref.cbSize = sizeOf<MONITORINFO>();
  getMonitorInfo(monitorFromWindow(hwnd, monitorDefaultToPrimary), info);
  return info;
}

int getWindowLong(DynamicLibrary user32, int hwnd, int index) {
  try {
    final fn = user32
        .lookupFunction<IntPtr Function(IntPtr, Int32), int Function(int, int)>(
          'GetWindowLongPtrW',
        );
    return fn(hwnd, index);
  } catch (_) {
    final fn = user32
        .lookupFunction<Int32 Function(IntPtr, Int32), int Function(int, int)>(
          'GetWindowLongW',
        );
    return fn(hwnd, index);
  }
}

int setWindowLong(DynamicLibrary user32, int hwnd, int index, int value) {
  try {
    final fn = user32
        .lookupFunction<
          IntPtr Function(IntPtr, Int32, IntPtr),
          int Function(int, int, int)
        >('SetWindowLongPtrW');
    return fn(hwnd, index, value);
  } catch (_) {
    final fn = user32
        .lookupFunction<
          Int32 Function(IntPtr, Int32, Int32),
          int Function(int, int, int)
        >('SetWindowLongW');
    return fn(hwnd, index, value);
  }
}

void runWhenSchedulerIdle(void Function() action) {
  try {
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.idle) {
      action();
    } else {
      Timer.run(() => runWhenSchedulerIdle(action));
    }
  } catch (_) {
    action();
  }
}

int setDisplayAffinity(DynamicLibrary user32, int hwnd, int affinity) {
  try {
    final fn = user32
        .lookupFunction<Int32 Function(IntPtr, Uint32), int Function(int, int)>(
          'SetWindowDisplayAffinity',
        );
    return fn(hwnd, affinity);
  } catch (e) {
    log('SetWindowDisplayAffinity error: $e');
    return 0;
  }
}
