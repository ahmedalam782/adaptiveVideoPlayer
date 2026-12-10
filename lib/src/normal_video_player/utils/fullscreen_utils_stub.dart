import 'dart:ui' show Rect;

typedef FullscreenChangeCallback = void Function(bool isFullscreen);

void enterBrowserFullscreen() {}
void exitBrowserFullscreen() {}
void markDesktopFullscreenExited() {}
bool isBrowserFullscreen() => false;
void listenToFullscreenChange(FullscreenChangeCallback callback) {}
bool enterDesktopPipMode({int width = 380, int height = 214}) => false;
void moveDesktopPipWindow(int deltaX, int deltaY) {}
void exitDesktopPipMode() {}
bool isDesktopPipMode() => false;
void enableWebAutoPictureInPicture(bool enabled) {}
void restoreDesktopWindowIfStuckInPip() {}
void applyDesktopScreenProtection(
  bool enabled, {
  void Function()? onScreenshot,
}) {}

/// No-op here: only Windows protects single regions.
void applyDesktopProtectionRegions(List<Rect> regions) {}
