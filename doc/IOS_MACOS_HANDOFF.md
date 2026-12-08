# iOS and macOS: what is left for 2.1.0

> **ليك يا أحمد:** على الماك اعمل `git pull`، افتح شات جديد في فولدر المشروع،
> واكتب: **"اقرأ `doc/IOS_MACOS_HANDOFF.md` ونفّذه"**.

2.1.0 was tested on web (Chrome), Windows and an Android emulator. See
[TEST_REPORT.md](TEST_REPORT.md). Nothing was built or run on iOS, macOS or
Linux. This file is the brief for doing iOS and macOS on a Mac.

## How to work with Ahmed

This does not carry over from the Windows machine, so it is written here.

- Reply in Egyptian Arabic.
- Test muted, and close every player, app, simulator and server afterwards.
- Show a change to the look and get a yes before coding it. Plain bug fixes do
  not need that.
- The package has no backend: values go in, callbacks come out, and the
  developer can replace any part of the UI.
- Do not publish to pub.dev unless asked.

## Build

```bash
flutter --version        # 3.47 or later
flutter pub get
flutter analyze
flutter test
cd example
flutter pub get
flutter test
flutter run -d <iphone simulator> --dart-define=EXAMPLE_MUTED=true
flutter run -d macos --dart-define=EXAMPLE_MUTED=true
```

Also build once with Swift Package Manager on and once with it off
(`flutter config --no-enable-swift-package-manager`, then `flutter clean`), and
put the setting back.

Building rewrites generated registrant files and `Podfile.lock`. Review them
before committing.

## Look at these first

These come from reading the code. None was run on an Apple device.

1. **YouTube PiP on iOS** starts on `AppLifecycleState.inactive`
   (`youTubeStartsPipOnLifecycle` in `lib/src/core/utils/player_rules.dart`).
   Pulling down Control Center or Notification Center, a permission dialog, or
   rotating into fullscreen may start it by mistake. Android had that bug.
2. **`autoPipOnBackground: false`** is ignored by YouTube.
3. **Normal video PiP on iOS** is in
   `lib/src/normal_video_player/mixins/normal_player_pip_mixin.dart`. Check that
   it still starts after switching to the next episode, because that makes a new
   player.
4. **macOS release entitlements** in the example have `network.client` but not
   `network.server`, which the debug ones have. YouTube is served from a local
   server, so try a YouTube video in a **release** build. If it fails, add the
   entitlement and say so in the README setup.
5. **`example/ios/Runner/Info.plist`** lists `screen-capture` under
   `UIBackgroundModes`. That is not a value Apple documents. Check whether
   anything needs it before removing it.

## Cases to run

Every card on the example's home screen, on an iPhone, an iPad and macOS.

| Case | What to try |
|---|---|
| Plain video | Play, pause, seek, double-tap skip, hold for 2x, speed, fullscreen, rotate |
| Quality and subtitles | Switch quality while playing and paused; switch language while paused; subtitles in fullscreen and in PiP |
| Course | Chapters on the timeline, lesson list, next lesson, next lesson while fullscreen, next episode card in the last 20 s (right in English, left in Arabic, clear of the control bar) |
| Series | Next episode starts at zero and keeps playing, audio track list |
| Live stream | LIVE badge, viewer count, no speed control |
| Loading, error, gestures | Broken link shows Retry; airplane mode while playing, then back |
| Mini player and PiP | Enter, expand, close; leave the app while playing and while paused; leave the page with the mini player open |
| Protection and cache | Screenshot and screen recording on a real device (the simulator does not show it) |
| Arabic and English | Direction, controls stay left to right, mirrored option |
| Your own look | Custom icons, colors and controls |
| YouTube video and live | Play, fullscreen and back, leave the app, Control Center while playing |
| Your own link | MP4 to YouTube and back on the same player |

Also on iOS: background audio, the silent switch, a phone call or Siri
interrupting, and Dynamic Type at the largest size.

Also on macOS: keyboard shortcuts (Space, arrows, M, F, Esc), mouse hover shows
and hides the controls, window resize down to a narrow width, the green
fullscreen button, and closing the window while playing.

For each bug: fix it, add a test where one is possible, and add a line to
`CHANGELOG.md` under 2.1.0 and a row to `TEST_REPORT.md`. Add iOS and macOS
columns to its "Tried by hand" table.

## Screenshots

Save to `assets/screenshots/` as JPEG: 640 px wide for portrait, 1400 px for
landscape. Use the same set as the other platforms:

- `ios-player.jpg`, `ios-course.jpg`, `ios-next.jpg`, `ios-arabic.jpg`,
  `ios-pip.jpg`, `ios-fullscreen.jpg`, `ios-settings.jpg`
- `macos-player.jpg`, `macos-course.jpg`, `macos-settings.jpg`,
  `macos-episodes.jpg`, `macos-fullscreen.jpg`

Then add iOS and macOS tables to the "Screenshots" section of `README.md`, and
update the sentence there that says they are not captured yet.

The sample videos in `example/lib/data/samples.dart` are Big Buck Bunny. The
existing screenshots show *Sintel*
(`https://download.blender.org/durian/trailer/sintel_trailer-1080p.mp4`,
© Blender Foundation, CC BY 3.0), used for the captures only. To match, point the
samples at it, move the chapters to 12, 26 and 40 seconds, and **put the file
back before committing**.

Capture only the app's window, not the desktop, and use a clean status bar:

```bash
xcrun simctl status_bar booted override --time 9:30 --batteryLevel 100 --batteryState charged --wifiBars 3
```

## Still open on the other platforms

Listed under "Seen and left as it is" in [TEST_REPORT.md](TEST_REPORT.md).
Ask Ahmed which of them to take on.

The images in `assets/release/` are the old concept designs. The README no
longer shows them, but they are still in the published package and are linked
from `doc/PLATFORM_DESIGNS.md`. Ask before deleting them.
