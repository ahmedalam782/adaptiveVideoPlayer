# 2.1.0 test report

The first four passes were run on Windows 11; the fifth is iOS and macOS, on a
Mac. Linux was not tested.

## Automated checks

- `flutter test` in the package.
- `flutter test test/sweep_test.dart` in `example`: every non-YouTube case at
  7 screen sizes, in English and Arabic. It presses each control, sends the
  keyboard shortcuts and gestures, leaves the page, and fails on any error,
  overflow, or video player that is never closed. It uses a fake video backend,
  so it plays nothing.

## Found and fixed

| # | Platform | Problem | Fix |
|---|----------|---------|-----|
| 1 | Windows | Fullscreen and mini player could resize **another app's window** when the app's own window was not found. | Only windows of this process are ever touched. |
| 2 | Windows, macOS | The mini player fallback asked for an OS PiP window on top of itself, showing the same video twice. | The extra request is made on web only. |
| 3 | All | A video that failed to load was never closed, once per attempt. | Failed players are released. |
| 4 | All | Leaving a page while the video was still loading started it with nothing on screen. | The player is released instead. |
| 5 | All | After leaving the page, the mini player's expand button hid the picture and left the sound playing. | The button is hidden once there is no page to return to. |
| 6 | All | A mini player left from another page kept playing over a new video. | It pauses when another video starts. |
| 7 | Tablet widths | The control bar squeezed the progress bar and could overflow. | The action buttons take less of the row below 900 px. |
| 8 | All | `video_initialized` was sent again on every fullscreen and mini player change. | Sent once per video. |
| 9 | All | The settings menu offered quality and subtitles for videos that have none. | Rows, and the button, appear only with data. |
| 10 | Web, desktop | Escape did not close the speed, settings, episodes or audio menus. | It closes them first. |
| 11 | Web, desktop, Arabic | The left and right arrow keys seeked opposite to the timeline. | They follow the timeline. |
| 12 | Phones | The brightness slider overlapped the buttons of an inline player. | Shown only from 260 px of height. |
| 13 | All | Keyboard and double-tap skips, speed, quality and subtitle changes sent no event, and the keyboard ignored `skipDuration`. | They are reported, and `skipDuration` is used. |
| 14 | Windows | A connection dropped after a long pause ended in an error screen. | Reloads once at the same position. Retry continues from there. |
| 15 | Windows, Linux | A broken link loaded forever. | Error after 30 seconds. |
| 16 | Android | Back with a menu open left the page, or left fullscreen. | Back closes the menu first. |
| 17 | All, Arabic | Mini player skip buttons, the time display and English subtitles or episode texts were laid out backwards. Retry was English. | Fixed, and Retry is translated. |
| 18 | All | A new `videoUrl` without a new `key` was ignored. | The new video plays. |
| 19 | All | The next episode opened at the previous video's position. | Starts at the beginning, keeps playing and stays in fullscreen. |
| 20 | All | A video failing in fullscreen would leave the screen sideways with no player. | Fullscreen is closed first. |
| 21 | Phones | The live viewer count was missing from the new phone layout. | Shown across from the LIVE badge. |
| 22 | Android | A missing file read as "format not compatible". | Reads as "failed to load". |
| 23 | Phones | Subtitles sat on top of the play and skip buttons in a short player. | Drawn smaller, below the buttons. |
| 24 | Android PiP | Subtitles filled most of the Picture-in-Picture window. | Scaled down with the window. |
| 25 | All | The episode rail showed two icons on top of each other when there was no thumbnail. | Only the play icon. |
| 26 | All | With the video paused, fullscreen had no subtitle and a new language kept the old line until play. | The current line shows at once. |
| 27 | Phones, desktop | The next episode card floated in the middle of the video on phones and was missing on desktop. | Bottom corner on every layout, above the control bar. |
| 28 | All, Arabic | Some texts stayed English: next episode, season, speed menu, web mini player and WebView2 message. | Arabic is built in. |
| 29 | Example | Picking a language with no translation file stopped the app on an error screen. | Only languages with a file are listed. |

## Tried by hand

| Case | Web | Windows | Android emulator |
|------|-----|---------|------------------|
| Plain video, seek, speed, fullscreen | yes | yes | yes |
| Quality and subtitles | yes | yes | yes |
| Course and series, next episode | yes | yes | yes |
| Live | yes | yes | yes |
| Broken link and Retry | yes | yes | yes |
| Mini player or PiP | yes | yes | yes |
| Screen capture protection | n/a | yes | yes |
| Custom look, Arabic and English | yes | yes | yes |
| YouTube video | yes | yes | yes |
| Own link, MP4 to YouTube and back | yes | yes | yes |

All sound was muted. "Web" is Chrome. On Windows, mouse hover (controls
reappearing and the timeline preview) was checked with injected mouse input.

## Second pass, after the code cleanup

The table above is from before the cleanup. This is what was tried by hand again afterwards, muted.

| Platform | Tried again | Not tried again |
|----------|-------------|-----------------|
| Web (Chromium browser) | Every example page, in English or Arabic. Mini player and restore, fullscreen, lock, menus, next episode card. | - |
| Windows | Plain video, fullscreen, picture-in-picture and back, series in Arabic with the next episode card. YouTube opened and reported `video_initialized`; its picture was not visible in the screen captures. | The other example pages. |
| Android emulator | Plain video, fullscreen, lock, picture-in-picture and back, series in Arabic (next card, episodes, audio and subtitles), quality sheet, live, error screen, own link, YouTube video and live. Course, mini player and custom look pages opened only. | Protection and cache, Arabic and English page, pressing Retry. |

iOS, macOS and Linux were not run.

Found and fixed in this pass: on web, an HLS stream with no end showed `-59:-0.0`
as its length (own link page). It now shows as live.

Seen once, cause unknown: on Windows, the first YouTube page opened after a
long session (fullscreen, picture-in-picture, series, next episode) showed
`Failed to initialize WebView2 ... CoInitialize has not been called`. Restarting
the app cleared it. YouTube opened without the error after a plain video and
after fullscreen. The failing order was not repeated.

## Seen and left as it is

- YouTube live on web and Windows: the player's LIVE badge sits over YouTube's own title.
- YouTube on Android and desktop: `video_initialized` has a `null` duration.
- YouTube ignores `autoPipOnBackground: false`.
- YouTube on iOS asks for picture-in-picture when the app turns inactive. Not tested.
- Phones draw their own layout, so `bottomBarLayout` and `showActionsInTopBar` change nothing there.
- In Arabic the separate-buttons layout mirrors the button order.
- Play, pause and skip inside the mini player send no event.
- Linux was not tested.

## Third pass, the new features

Tried by hand with the sound off. Web and the Android emulator (in Arabic);
Windows only where it says so. iOS, macOS and Linux were not tested.

| Case | Web | Android emulator | Windows |
|------|-----|------------------|---------|
| Watching features | yes | yes | no |
| Outside controller | yes | no | no |
| Reels, stories, sound only, list and slider | yes | yes | no |
| Ads before and during, banner | yes | yes | no |
| Fullscreen in and out during an ad | no | yes | no |
| TV list, playing-on screen, stop | yes | yes | no |
| Refused device | yes | yes | no |
| Download, then play with the network off | not supported | yes | no |
| Download, then play the saved file | not supported | yes | yes, by a script |
| Quality note, lessons done count | yes | no | no |

Casting and the device check were tried with stand-ins in the example, not with
a real TV or licence server.

The example sweep now opens the new pages too. It found the lessons done count
pushing the lesson list header off a small phone, which is fixed.

## Live stream with the network cut

A public test broadcast, served through a local proxy that cut it on purpose,
muted. Direct HLS only, not YouTube. Times are from the network returning to the
picture playing again.

| Platform | Before: 6 s cut | Before: 30 s cut | After: 6 s cut | After: 30 s cut |
|----------|-----------------|------------------|----------------|-----------------|
| Web (Chrome) | carried on, about 2 s behind | froze, then "format not compatible" | carried on, no reload | back in about 5 s |
| Android emulator | carried on | "Failed to load video" | stopped about 2 s, back | back in about 6 s |
| Windows | froze for good | froze for good | back in about 15 s | back in about 5 s |

After the fix each came back at the live edge with no tap. Windows is slower when
an attempt starts while the network is still down, because that attempt hangs for
10 seconds. Not tried on iOS, macOS or Linux, and not with a real Wi-Fi drop.

In the desktop app's built-in browser, a muted video also pauses whenever its
pane is hidden ("paused to save power"), so web was measured in headless Chrome.

## Fourth pass, the menus and the countdown

Tried by hand with the sound off, after the menus were redrawn and the next
episode countdown was added.

| Case | Web (headless Chrome) | Windows (release) | Android emulator (release) |
|------|-----------------------|-------------------|----------------------------|
| Settings menu | card above its button, also while playing | card, English and Arabic | sheet, fullscreen and inline, Arabic |
| Quality, speed, subtitles lists | yes | no | subtitles |
| Audio list | no | no | yes, Arabic |
| Countdown, then the next one plays | yes | yes, Arabic | yes, English; Arabic fill seen |
| Mute kept on the next episode | not checked | yes | not checked |

Automated, on the same code: `flutter analyze`, the package and example tests,
and the web (wasm), Windows and Android release builds.

Seen once in headless Chrome and not reproduced: one capture, about 18 seconds
after a seek near the end of an episode, was a blank white page. Two more runs,
one captured up to 28 seconds after the seek with the console watched, played
the next episode with no error.

On this PC the Android release build fails in
`:video_player_android:lintVitalAnalyzeRelease`: Android lint crashes
(`List.removeLast()`, which Java has only from version 21) while Gradle runs on
Java 17, set by `org.gradle.java.home` in `example/android/gradle.properties`.
The app was built by leaving
the lint tasks out (`./gradlew assembleRelease -x lintVitalAnalyzeRelease
-x lintVitalReportRelease -x lintVitalRelease`). The crash is inside the lint
tool, not in this package. A build on a newer Java has not succeeded yet: the one
try died with the PC nearly out of memory.

## Fifth pass, iOS and macOS

Run on a Mac, on an iPhone simulator (iOS 27.2), an iPhone 12 Pro Max (release
build) and macOS (debug build).

| Case | iPhone simulator | iPhone | macOS |
|------|------------------|--------|-------|
| Plain video, series, episodes, settings, Arabic | yes | yes | series in English |
| Fullscreen | yes | yes | YouTube only |
| Live with rewind, pause and play, back to LIVE | yes | yes | yes |
| YouTube video and picture-in-picture button | not checked | yes | yes |

Not tried: casting to a real Chromecast or an AirPlay TV, DRM, Linux.
Android, web and Windows were not run again after these changes; the automated
checks cover the shared code only.
