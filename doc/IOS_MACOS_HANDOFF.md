# iOS and macOS: what is left for 2.1.0

> **Status:** done on a Mac. The results are in [TEST_REPORT.md](TEST_REPORT.md);
> what follows is the original brief, kept for reference.

> **ليك يا أحمد:** على الماك اعمل `git pull`، افتح شات جديد في فولدر المشروع،
> واكتب: **"اقرأ `doc/IOS_MACOS_HANDOFF.md` ونفّذه"**.

2.1.0 was tested on web (Chrome), Windows and an Android emulator, last with
the new menus and the next episode countdown. See
[TEST_REPORT.md](TEST_REPORT.md). Nothing was built or run on iOS, macOS or
Linux. This file is the brief for doing iOS and macOS on a Mac.

Before starting, check that the pull brought the countdown:
`git log --oneline -8` should include "feat: count down to the next episode".
If it does not, the Windows commits were not pushed yet; tell Ahmed.

## After iOS and macOS: publishing

2.1.0 is not on pub.dev yet. When the Apple work is done and Ahmed says so:

1. `flutter pub publish --dry-run` (about 700 KB, no warnings).
2. Update `CHANGELOG.md` and `doc/RELEASE_NOTES.md` with the Apple results.
3. Tag and publish only after he asks for it.

The README screenshots are loaded from `master`, so push before publishing.

## How to work with Ahmed

This does not carry over from the Windows machine, so it is written here.

- Reply in Egyptian Arabic.
- Test muted, and close every player, app, simulator and server afterwards.
- Show a change to the look and get a yes before coding it. Plain bug fixes do
  not need that.
- The package has no backend: values go in, callbacks come out, and the
  developer can replace any part of the UI.
- Do not publish to pub.dev unless asked.
- No AI co-author or "Generated with" lines in commits or pull requests.
- `master` is protected. A direct push goes through with admin rights and
  skips the checks, so say that before doing it.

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

`example/android/gradle.properties` sets `org.gradle.java.home` to a Windows
folder, so an Android build of the example fails on the Mac. iOS and macOS do not
read it. Ask Ahmed before removing the line.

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

## Live reconnect

New in 2.1.0, and the one thing most likely to behave differently on Apple.
When a live stream drops, the player should:

- show the loading indicator over the last picture and keep trying,
- come back by itself at the newest moment of the broadcast, with no tap,
- stay paused if the viewer had paused it,
- show the error with Retry after 10 minutes,
- stop trying when the page is left.

The code is in `lib/src/normal_video_player/`:
`mixins/normal_player_live_reconnect_mixin.dart` and
`utils/network_controller_io.dart`. It reconnects on an error, on the engine
saying the stream ended, or after 20 seconds of loading. iOS and macOS play
through AVFoundation, which was not tried, so which of the three fires there is
unknown.

For comparison, after a 30 second cut web, Windows and Android were playing
again 5 to 6 seconds after the network returned. The table is in
[TEST_REPORT.md](TEST_REPORT.md).

On top of cutting the network for 6 and for 30 seconds, check that:

- pausing a live stream for a minute does **not** reconnect it,
- a short cut that the player rides out by itself does not reload the stream,
- after it comes back, it keeps playing for two more minutes.

**Cutting the network.** On a real iPhone, use airplane mode on the "Live
stream" card. The simulator uses the Mac's network, so either turn Wi-Fi off, or
run the script below. It serves the same test broadcast and cuts it on purpose.
Save it outside the repository.

```python
# live_proxy.py CUT_AFTER CUT_SECONDS
import sys, time, urllib.request
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

UP = "https://demo.unified-streaming.com/k8s/live/stable/live.isml/"
AFTER, CUT = float(sys.argv[1]), float(sys.argv[2])
first = None


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        global first
        path = self.path.lstrip("/").split("?")[0]
        if first is None and path.endswith(".ts"):
            first = time.time()
        since = 0 if first is None else time.time() - first
        if first is not None and AFTER <= since < AFTER + CUT:
            print(f"{since:6.1f} cut")
            self.close_connection = True
            return
        with urllib.request.urlopen(UP + path, timeout=15) as r:
            body, kind = r.read(), r.headers.get("Content-Type")
        self.send_response(200)
        self.send_header("Content-Type", kind)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)


ThreadingHTTPServer(("127.0.0.1", 8770), Handler).serve_forever()
```

```bash
python3 live_proxy.py 20 30
```

Then point `Samples.liveHls` in `example/lib/data/samples.dart` at
`http://127.0.0.1:8770/.m3u8`, run the app, open "Live stream", and **put the
line back before committing**. The macOS example has no App Transport Security
exception in its `Info.plist`, so if the address is refused there, add one for
the test only.

## Cases to run

Every card on the example's home screen, on an iPhone, an iPad and macOS.

| Case | What to try |
|---|---|
| Plain video | Play, pause, seek, double-tap skip, hold for 2x, speed, fullscreen, rotate |
| Quality and subtitles | Switch quality while playing and paused; switch language while paused; subtitles in fullscreen and in PiP |
| Menus | Quality, speed, CC and settings: a card above its button on macOS and iPad, a bottom sheet on iPhone (over the whole screen when the player is small); English and Arabic |
| Course | Chapters on the timeline, lesson list, next lesson, next lesson while fullscreen, next episode card in the last 20 s (right in English, left in Arabic, clear of the control bar) |
| Series | Next episode starts at zero and keeps playing, audio track list |
| Countdown (Course and Series) | The grey fill takes 10 s, then the next one plays, also after the video ends; pause and an open menu hold it; Watch credits cancels it; Arabic fills from the right |
| Live stream | LIVE badge, viewer count, no speed control, and the reconnect checks above |
| Loading, error, gestures | Broken link shows Retry; airplane mode while playing, then back |
| Mini player and PiP | Enter, expand, close; leave the app while playing and while paused; leave the page with the mini player open |
| Protection and cache | Screenshot and screen recording on a real device (the simulator does not show it) |
| Arabic and English | Direction, controls stay left to right, mirrored option |
| Your own look | Custom icons, colors and controls |
| YouTube video and live | Play, fullscreen and back, leave the app, Control Center while playing; cut the network during a live (the new reconnect does not cover YouTube) |
| Your own link | MP4 to YouTube and back on the same player |
| Watching features | Resume question, skip intro, a cue question, free preview, watermark, seek thumbnails, your own buttons, replay at the end |
| Outside controller | Play, pause, seek and speed from the page's buttons |
| Reels, stories, sound only, list and slider | Swiping stops the last sound; sound only in the background and on the lock screen; many previews at once |
| Ads and banner | Before and during the video, skip, fullscreen in and out during an ad |
| TV list and device check | The screens only: casting and DRM are your own libraries, and AirPlay is not built in |
| Download | Download, then play with the network off. The example saves to the temporary folder; a real app would use `path_provider` |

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

The images in `assets/release/` are the old concept designs. `.pubignore` now
leaves them, and the unused fonts, out of the published package. They are still
in the repository and linked from `doc/PLATFORM_DESIGNS.md`. Ask before
deleting them.
