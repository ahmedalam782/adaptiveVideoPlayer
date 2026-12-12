## 2.1.0

### Added

- **Added:** A usage skill for AI coding agents, in `skills/adaptive-video-player-usage/SKILL.md`, that adds or upgrades the package in your app.
- **Added (live rewind):** A live stream that keeps its past shows a seek bar inside the control bar, with how far behind you are and a **LIVE** button back to the edge. On iPhone and macOS the window is read from the HLS playlist; elsewhere it comes from the player.
- **Added:** `VideoConfig.freshUrl` asks for a new address each time the video opens again, for signed links that expire. Added the `video_error` analytics event with what was being done, the message and the address.
- **Added (casting):** The companion package `adaptive_video_player_cast` finds Chromecast TVs on the Wi-Fi (Android and iOS), plays the video there from the same second, and opens the AirPlay sheet on iPhone. The main package is unchanged: `AdaptiveCastController.config(url)` returns the `CastConfig` you already had. It needs iOS 16 and the setup in `cast/README.md`. Known issue: `flutter_chrome_cast` 2.0.0 fails to build on iOS with Swift Package Manager; the workaround is in `cast/README.md`.
- **Added (watching):** `headers`, `startAt` with a resume question, `onProgress`, `onCompleted`, `poster`, `skipIntro`, `cues`, `preview`, `watermark`, `seekThumbnail`, your own `buttons` and an end screen with replay.
- **Added:** `AdaptivePlayerController`.
- **Added (HLS qualities):** An `.m3u8` link with no `qualities` now lists the playlist's own qualities, with "Auto" first. Turn it off with `autoHlsQualities: false`.
- **Added:** `AdaptiveReelsPlayer`, `AdaptiveStoriesPlayer`, `AdaptiveAudioPlayer`, `AdaptiveVideoPreview` and `AdaptiveVideoSlider`.
- **Added:** `ads`, `banners`, `download` (`VideoDownload`, `AdaptiveDownloadList`), and `cast` and `drm` screens that call your own libraries. The package does not cast or decrypt.
- **Added:** `VideoQuality.note`, a loop switch in the phone settings and a done count in the lesson list.
- **Added:** `PlayerPlaybackConfig.nextEpisodeCountdown`. A fill crosses the **Next episode** button and the player moves on; **Watch credits** cancels it. Off by default.
- **Added:** `PlayerTextConfig` fields `watchCreditsText`, `seasonText`, `previousText`, `nextText`, `minimizeText`, `webViewRequiredText` and `downloadWebViewText`. `PlayerTextConfig.arabic()` is no longer deprecated.
- **Added:** `PlayerTextConfig` fields `lockScreenText`, `screenLockedText`, `tapToUnlockText` and `defaultTrackText`.
- **Added:** YouTube videos send `video_initialized`, `video_played`, `video_paused`, `video_ended` and the mini player events to `onAnalyticsEvent`.
- **Added:** `PlayerTextConfig.retryText`, translated in the six built-in languages.
- **Added:** `video_seek` from the keyboard and double tap, plus `speed_changed`, `quality_changed` and `subtitle_changed`. The keyboard skip now follows `skipDuration`.

### Changed

- **Changed (live on touch screens):** A tap on the picture only shows or hides the controls. Pausing is left to the play/pause button, and the center button on phones can now be tapped.
- **Changed (mini player on phones):** On a phone the mini player is a bar along the bottom with a small picture, the lesson title, the course name, play or pause, close and a progress line, as designed. Without a title it stays a floating window.
- **Changed (reels icons):** The like, comment, share and send icons and the comment sheet's send button follow the design's icon family instead of the Material ones.
- **Changed (Android picture-in-picture):** The three buttons use the design's back 10, pause or play, and forward 10 icons instead of the system ones.
- **Changed (screen capture):** On Android and Windows `preventScreenCapture` turns only the video black in screenshots and recordings, not the whole screen. Full screen and YouTube still protect the whole window.
- **Changed (YouTube):** The player is YouTube's own on every platform. It no longer forces medium quality, hides cards, or asks for reduced branding. The extra mini player button is off by default on Android, which goes to picture-in-picture when you leave the app. On iPhone it is on, because iOS starts picture-in-picture reliably only from a tap; set `showMiniPlayerButton: false` to hide it. Set `showMiniPlayerButton: true` to show it on Android.
- **New look:** One glass control bar on desktop and tablet, a matching phone layout, and restyled menus, error, lock, double-tap and mini player states.
- **Menus:** Quality, speed, subtitles, audio, loop and settings are short lists with a check on the current choice. On desktop, web and tablet each opens as a card above its own button; on phones as a bottom sheet. The quality and CC buttons open their own list, audio and loop are rows in Settings, and the settings menu can no longer be dragged.
- **Changed (speed):** The speeds are 0.75, 1, 1.25, 1.5 and 2. `ResponsiveSpeedSheet` and the other speed stepper classes are deprecated.
- **Changed defaults (texts):** `playerSettingsText` is "Settings", `qualityText` "Quality", `playbackSpeedText` "Speed" and `loopVideoText` "Loop", in every built-in language. Added `loopOnText` and `loopOffText`. In Arabic, subtitles off now reads "بدون".
- **New icons:** A rounded icon family replaces the Material defaults. Your own `PlayerIcon` overrides are used as before.
- **Changed defaults:** `bottomBarLayout` is now `BottomBarLayout.inline`; the accent is `#4D8DFF` with a white thumb; loading and error colors are white.
- **Changed defaults:** `mirrorProgressBarInRtl` is now `false`, so media controls stay left to right in Arabic. Set it to `true` to mirror them.
- **Changed:** The next episode card now sits in the bottom corner (right in English, left in Arabic) on phones, tablets and desktop, in the last 20 seconds, with **Watch credits** to dismiss it. Before, phones showed it in the middle of the video and desktop did not show it.
- **Changed:** Built-in Arabic. When the player is Arabic, every text still at its English default is shown in Arabic. An Arabic app that wants English passes `PlayerTextConfig.english()`.
- **Changed (YouTube web mini player):** Times from one hour up read `1:15:00`, not `75:00`.
- **Phone:** The labelled action row is replaced by icons in the top row and chips in the bottom bar.
- **Example:** Rewritten as a list of cases. Each page sends only the data for its case and lists the events the player calls back.
- **Changed:** In `video_initialized`, `duration` can now be `null`, for live and unknown lengths, where it used to be a number. Read it as `int?`.
- **YouTube:** On Android, iOS and desktop the package no longer hides YouTube's autoplay switch. Its other rules for restyling the YouTube player were not taking effect and are removed, so the player looks as YouTube ships it.

### Fixed

- **Fixed:** A mini player closed after its page was left no longer keeps a one-second timer running.
- **Fixed (live on iPhone and macOS):** The position of a live stream stood still and every seek landed hours back, because Apple reports no length for it. Pause and play, the LIVE button and fullscreen now stay at the live edge.
- **Fixed (YouTube):** The picture-in-picture button waits until the video has started, shows on desktop with YouTube's newer player, hides while a menu is open and in fullscreen, and sits beside the fullscreen button in Arabic on phones.
- **Fixed:** A quality that fails to open goes back to the one that was playing, audio-only renditions are left out of the HLS quality list, a stream that keeps its sound in separate playlists gets no quality list (a picked quality played without sound), and the skip buttons follow a mirrored timeline.
- **Fixed (YouTube on iPhone):** The player now knows it is on an iPhone even though it sends a desktop User-Agent, so Picture-in-Picture is no longer cancelled half a second after it starts. The mini player button shows on iPhone by default (`PlayerVisibilityConfig.showYouTubePipButton`). **Known issue:** leaving the app does not start Picture-in-Picture by itself on iOS 27, because iOS refuses it for web video once the app is leaving; the button inside the player works.
- **Fixed (YouTube fullscreen on iPhone):** Leaving fullscreen turns the screen back to portrait.
- **Fixed (ads):** The skip countdown no longer stops at 3, and closing an ad no longer stalls the video.
- **Fixed (AirPlay and TV):** A video that ended and is played again on a TV loads again when the TV bounces it back to the end. The hidden Picture-in-Picture player no longer takes the AirPlay route, which made the video flicker.
- **Fixed (YouTube):** The extra picture-in-picture button now hides with YouTube's own controls, also on Windows, where it comes back when the mouse moves.
- **Fixed:** A custom `analyticsService` now receives the events of direct videos, not only YouTube ones.
- **Fixed:** "Next" after a video has ended starts the next one playing.
- **Fixed (Arabic):** Web mini player tooltips, the WebView2 message, the season label and the speed menu were English.
- **Fixed (Example):** Picking a language without a translation file no longer stops the app on an error screen, and its sample titles are Arabic in Arabic.
- **Fixed (Web):** A stream with no end showed a broken time such as `-59:-0.0`. It now shows as live.
- **Fixed:** The next button shows only when there is a next episode in `episodes` or you pass `onNextEpisode`.
- **Fixed:** The title is drawn once. The bottom bar shows it only when the top row does not, such as in fullscreen.
- **Fixed:** Live videos no longer show the speed control.
- **Fixed:** A `qualities` list no longer turns a live video off. The player is live when `VideoConfig.isLive` or the selected `VideoQuality.isLive` is `true`.
- **Fixed:** A browser that refuses picture-in-picture no longer logs an uncaught error.
- **Fixed:** On Android, going fullscreen in a playing YouTube video no longer drops the app into Picture-in-Picture. Leaving the app still opens it.
- **Fixed (Windows):** Fullscreen and the mini player only resize your app's own window. Before, if it was not found, another app's window in front could be resized.
- **Fixed:** Players that fail to load, or finish loading after you left the page, are now released. Before, the second kind could play with nothing on screen.
- **Fixed:** After leaving the page, the mini player no longer shows an expand button that hid the picture and kept the sound. It pauses when another video starts.
- **Fixed (Windows, macOS):** The mini player no longer asks for a second picture-in-picture window on top of itself.
- **Fixed:** The control bar no longer squeezes the progress bar on tablet widths.
- **Fixed:** `video_initialized` and `video_ended` are sent once per video, not again on fullscreen and mini player changes.
- **Fixed:** The settings menu and its button appear only when there are qualities or subtitles to choose.
- **Fixed:** Escape closes an open menu, and in Arabic the arrow keys follow the timeline.
- **Fixed:** A paused video shows the right subtitle line after going fullscreen or picking another language.
- **Fixed:** Subtitles no longer cover the centre buttons on a short phone player, or the picture in a Picture-in-Picture sized one.
- **Fixed:** On a small phone player the brightness slider no longer overlaps the buttons.
- **Fixed:** Passing a new `videoUrl` to a player that is already on screen now plays the new video, YouTube links included. Before, the old one stayed unless you gave the widget a new `key`.
- **Fixed:** Picking another episode starts it from the beginning, not from the old video's position. It keeps playing, stays in fullscreen and keeps the viewer's volume and speed.
- **Fixed:** If a video fails while in fullscreen, the player leaves fullscreen to show the error.
- **Fixed:** The Back button closes an open menu first, then fullscreen, then the page.
- **Fixed:** A dropped connection reloads the video once where it stopped, and Retry continues from there.
- **Fixed (Live):** A direct live stream that drops now comes back by itself at the newest moment of the broadcast. The player keeps trying for 10 minutes, then shows the error with Retry. Before, it could freeze or stay on the error.
- **Fixed (Windows, Linux):** A link that cannot be opened shows the error after 30 seconds instead of loading forever.
- **Fixed (Android):** A missing file reads as "failed to load", not "format not compatible".
- **Fixed (Arabic):** Skip buttons and times in the mini player and separate-buttons layout stay left to right, and subtitles and episode texts read in their own language's direction.

### Good to know

- **Compatibility:** The minimum stays Flutter 3.47 and Dart 3.13, as in 2.0.4. Checked with Flutter 3.47.0: analysis is clean and all tests pass.
- **Internal:** Helper methods that built widgets became widget classes, and there is less repeated code. Time formatting is shared.
- **Smaller download:** Old design images and unused fonts are left out of the published package, which goes from about 15 MB to under 1 MB.

## 2.0.4

- **Fix (Static analysis):** Migrated every `package:flutter/material.dart` import to `package:material_ui/material_ui.dart` across the package, tests and example app, resolving the 98 deprecation lints reported by pub.dev.
- **Breaking (Compatibility):** Added the `material_ui: ^1.11.1` dependency and raised the minimum to Flutter 3.47+ (Dart 3.12+).
- **Quality Assurance:** 260 unit and widget tests pass; `flutter analyze` reports no issues.

## 2.0.3

- **Fix (WASM import graph):** Removed direct `dart:io` platform checks from shared PiP/player code, conditionally exported the local HTTP server, and kept the native caching package export out of web builds.
- **Compatibility:** Requires Flutter 3.44+ and Dart 3.12+ for the plugin-author Kotlin migration. Android hosts using legacy AGP must supply Kotlin 2.0+; the example uses Kotlin 2.2.20.
- **Fix (Android Built-in Kotlin):** Configured JVM 17 through `kotlin.compilerOptions` and removed legacy Kotlin plugin and `android.kotlinOptions` configuration.
- **Quality Assurance:** 260 unit and widget tests pass; `flutter analyze` reports no issues.

## 2.0.2

- **Fix (Android Built-in Kotlin):**
  - Migrated `android/build.gradle` from legacy `buildscript {}` + `apply plugin:` pattern to modern declarative `plugins {}` block, resolving the pub.dev "Legacy Kotlin configuration detected" warning.
- **Quality Assurance:**
  - 100% test pass rate across 260 unit and widget tests with zero static analysis warnings.

## 2.0.1

- **Feature (Background Auto-PiP across Native Platforms):**
  - Added automatic Picture-in-Picture mode when the application is minimized or backgrounded during active playback across all native platforms (**Android, iOS, Windows, macOS, and Linux**).
  - **Web (Chrome 120+ / Edge)**: Added standard `autopictureinpicture` HTML attribute support with continuous `MutationObserver` synchronization. Supported Chromium browsers now automatically pop out the video into native OS PiP upon switching tabs or navigating away during active playback.
  - **Windows & macOS**: Seamlessly transitions minimized/backgrounded windows into a compact, always-on-top floating PiP window (`380x214`) positioned at the bottom-right corner without enlarging or getting stuck in full-size.
  - **iOS 14.2+**: Enabled seamless native inline auto-PiP using `AVPictureInPictureController.canStartPictureInPictureAutomaticallyFromInline`, synchronous background playback coordination, and automatic unmute/mute state handoff.
  - **Android 12+ (API 31+)**: Enabled native seamless transitions via `PictureInPictureParams.Builder.setAutoEnterEnabled(true)`.
  - **Android 8.0–11 (API 26–30)**: Added `onUserLeaveHint` listener support in `AdaptiveVideoPlayerPlugin` and example `MainActivity`.
  - **Linux**: Gracefully transitions to in-app floating mini-player overlay during background lifecycle events.
- **Enhancement (Universal PiP Controls in Normal Video Player):**
  - Enabled on-screen Picture-in-Picture (PiP / mini-player) button across all platforms (phones, tablets, desktop, and web) in `NormalVideoPlayer`.
  - Resolved YouTube desktop PiP re-sync issue on Windows, ensuring the PiP button immediately restores upon closing PiP without requiring fullscreen toggling.
- **Fix (PiP & Compact Layout Responsive Overflow):**
  - Resolved `RenderFlex` overflow errors in `MobilePlayerChrome` by dynamically adjusting vertical padding, hiding top bar when height < 95px, and scaling transport controls with `FittedBox`.
- **Quality Assurance:**
  - 100% test pass rate across 260 unit and widget tests with zero static analysis warnings.

## 2.0.0

- **Feature (Anti-Screen Capture Shield):**
  - Added `preventScreenCapture` toggle in `VideoConfig`.
  - Automatically turns the window/video surface solid black in screenshots and screen recordings on Android (`FLAG_SECURE`) and Windows (`SetWindowDisplayAffinity(WDA_MONITOR)`).
  - Managed by reference-counted `ScreenProtectionService` with automatic cleanup across player disposal and route transitions.
- **Feature (Offline Disk Caching):**
  - Added `enableCache` toggle in `VideoConfig` leveraging `CachedVideoPlayerPlus` for caching network streams locally for instant replay and offline playback.
- **Enhancement (Horizontal Scroller & Mouse Drag):**
  - Added persistent horizontal `Scrollbar`, navigation chevron buttons (`<` / `>`), auto-scroll to selected item, and global mouse-drag support (`PointerDeviceKind.mouse`) across web and desktop.
- **Architectural Overhaul:**
  - Netflix-style bold percentage circular loader, dual-column audio and subtitle picker, episodes drawer, and speed stepper popups.
  - Zero static analysis warnings and 100% test pass rate across all 246 tests.

## 1.3.3

- **Full WASM Readiness & Platform Support (20/20 on pub.dev):**
  - Resolved `dart:io` leakage into Flutter Web and WASM compiler graphs by migrating `adaptive_controls.dart` to use conditional web-safe video player abstractions.
  - Decoupled platform initialization (`AdaptiveVideoPlayerPlatform`) into `platform_init_io.dart` and `platform_init_stub.dart`, isolating desktop/IO-specific backends (`video_player_media_kit`) from Web and WASM targets.
  - Achieved official **WASM-ready** status on pub.dev and full 20/20 platform support points.
  - Formatted entire repository adhering strictly to standard Dart format guidelines (50/50 static analysis score).

## 1.3.2

- **Feature (Localization):** Added customizable and localizable text labels in `PlayerTextConfig`:
  - `qualityText`: Label for video resolution/quality selection menu (defaults to `'Quality (Resolution)'`).
  - `autoText`: Label for automatic quality resolution (defaults to `'Auto'`).
  - `subtitlesText`: Label for subtitles menu (defaults to `'Subtitles'`).
  - `offText`: Label for disabled subtitles track (defaults to `'Off'`).
  - `noQualitiesAvailableText`: SnackBar feedback message when no resolutions are available (defaults to `'No qualities available'`).
  - `noSubtitlesAvailableText`: SnackBar feedback message when no subtitles are available (defaults to `'No subtitles available'`).
- **Enhancement (UI/UX):**
  - Refactored `AdaptiveControlsLayer` bottom bar with flexible and overflow-safe time layout (`Expanded`, `Flexible`, `FittedBox`), preventing render overflow issues on smaller mobile screens.
  - Reduced control icon button constraints and optimized spacing for a cleaner and more compact player interface.
  - Wrapped fullscreen video player view in explicit LTR directionality to prevent mirror layout bugs when playing videos inside RTL localized apps.
  - Styled feedback SnackBars using player theme's `settingsBackgroundColor` and `settingItemTextStyle` with floating behavior.

## 1.3.1

- **Maintenance:** Achieved full WebAssembly (WASM) compatibility on Flutter Web.
  - Refactored `video_player` imports to conditionally route to a native re-export or a custom web-safe controller/widget implementation.
  - Bypassed the transitive `dart:io` import in the official `video_player` package for web builds.
  - Declared `video_player_platform_interface` explicitly in the dependencies list.

## 1.3.0

- **Maintenance:** Upgraded `youtube_player_flutter` to version `10.0.1`.
  - Migrated controller APIs to use parameters and async duration streams.
  - Rewrote the position display, remaining display, and progress bar to use `StreamBuilder` and listen to `controller.videoStateStream` asynchronously.
- **Maintenance:** Explicitly declared support for all six platforms (`android`, `ios`, `linux`, `macos`, `web`, `windows`) in `pubspec.yaml` to ensure correct scoring on pub.dev.
- **Tests:** Created a fake WebView platform interface implementation to resolve WebView platform assertions in test environments, and upgraded all tests to pass.

## 1.2.3

- **Major Feature:** Added full **Windows** and **Linux** platform support — package now supports **all 6 platforms** (20/20 on pub.dev).
  - **Windows:** Uses `video_player_win` for normal video playback (compatible with `flutter_inappwebview`).
  - **Linux:** Uses `video_player_media_kit` (`media_kit` backend) for normal video playback.
- **New API:** Added `AdaptiveVideoPlayerPlatform.ensureInitialized()` — a single-line setup to enable desktop video playback in your `main()`.
- **Fix:** Moved YouTube player fullscreen button to appear after the YouTube logo in the bottom bar and increased icon size for better visibility.
- **Documentation:** Updated README with new platform support table, combined Windows & Linux setup guide, and updated FAQ.

## 1.1.1

- **Documentation:** Complete README overhaul with comprehensive usage examples, full configuration reference tables, platform permissions & setup guide, FAQ section, architecture overview, and contributing guidelines.
- **Documentation:** Added platform demo GIFs (Android, iOS, Windows, macOS, Web) to the README.
- **Documentation:** Added feature comparison table and platform-specific YouTube behavior details.

## 1.1.0

- **Major Feature:** Added Live Stream support with a dynamic "LIVE" indicator and adjustable Viewer Count (`isLive`, `viewerCount`).
- **Major Feature:** Added Quality Selection (Resolution/source picker) for dynamic MP4/HLS stream switching.
- **Major Feature:** Added Subtitle/CC Support parsing (SRT/VTT formats).
- **Major Feature:** Externalizing Custom UI Builders (`controlsBuilder`, `subtitleBuilder`) for complete custom overlay creation.
- **Enhancement:** Implemented Safe External Link Handling (Now opens YouTube external URLs like logos in the system browser securely rather than breaking the player).
- **Refactoring:** Removed the heavy `chewie` dependency out completely and engineered a fully integrated and adaptive built-in custom video playback control logic.
- **Refactoring:** Replaced `dart:html` with `package:web` completely, making the package **100% WASM ready** for advanced Web platform outputs.
- **Documentation:** Added a comprehensive Flutter example application demonstrating MP4 and YouTube video playback, and updated README instructions for Android.
- **Documentation:** Fixed README.md formatting and pubspec.yaml topic limits to achieve maximum 160 points on pub.dev.

## 1.0.4

- Fix `NormalVideoPlayer` playback on Web not rendering (removed dart:io dependency internally)

## 1.0.3

- Make web platform fully WASM-compatible by replacing dart:html with package:web

## 1.0.2

- Fix web platform compatibility issue from underlying dart:io import

## 1.0.1

- Enhanced platform architecture, fixed displays, and updated utilities and test dependencies

## 1.0.0

- Initial release
- Adaptive video player with automatic YouTube/direct video detection
- YouTube player with native controls on mobile (Android/iOS)
- YouTube player with InAppWebView + localhost server on Windows Desktop (fixes Error 153)
- YouTube player with HTML iframe on Web
- Normal video player powered by Chewie (MP4, MOV, AVI, MKV, WebM, etc.)
- Support for network URLs, local files, and in-memory video bytes
- Customizable player styling, text labels, and control visibility
- BLoC/Cubit state management
- Fullscreen mode with state preservation
- Settings panel (auto-play, loop, force HD, captions, mute)
- Seek forward/backward controls on mobile
- Cross-platform support: Android, iOS, Windows, Web
