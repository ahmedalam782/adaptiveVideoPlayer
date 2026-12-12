# 🎥 Adaptive Video Player

A comprehensive Flutter video player package that seamlessly handles both **YouTube videos** and **direct video URLs** with adaptive player selection. Works on **Android, iOS, macOS, Windows, Linux, and Web** — with platform-specific engines tuned for each target.

[![pub package](https://img.shields.io/pub/v/adaptive_video_player.svg)](https://pub.dev/packages/adaptive_video_player)
[![Flutter](https://img.shields.io/badge/Flutter-3.47%2B-02569B?logo=flutter)](https://flutter.dev)
[![Platforms](https://img.shields.io/badge/Platforms-Android%20%7C%20iOS%20%7C%20macOS%20%7C%20Windows%20%7C%20Linux%20%7C%20Web-blue)](https://flutter.dev)
[![WASM Ready](https://img.shields.io/badge/WASM-Ready-brightgreen)](https://dart.dev/web/wasm)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

---

## 🎉 What's New in 2.1.0

- **New look:** one glass control bar on desktop and tablet, a matching phone layout, and a new rounded icon set. Your own icons, colors, texts and controls still replace any of it.
- **Next episode card:** in the last 20 seconds it sits in the bottom corner, right in English and left in Arabic, with **Watch credits** next to it. Set `nextEpisodeCountdown` and a fill crosses the button, then the next episode starts by itself.
- **Simpler menus:** quality, speed, subtitles, audio, loop and settings are short lists, a card above its button in a window and a bottom sheet on phones.
- **Arabic built in:** an Arabic app gets Arabic player texts without passing any.
- **Switch videos in place:** pass a new `videoUrl` and the same player plays it, staying in fullscreen.
- **Watching features:** resume, skip intro, questions at set times, free preview lock, watermark, end screen, poster, request headers, progress callbacks and your own buttons.
- **Ads and more:** video ads and banners, offline download, and screens for TV casting and a device check that you connect to your own libraries.
- **Other shapes:** reels, stories, a sound-only player, a video slider and list previews.
- **Control from your code:** `AdaptivePlayerController`.
- **Live rewind:** a live stream that keeps its past gets a seek bar and a **LIVE** button back to the edge.
- **Real casting:** the companion package [`adaptive_video_player_cast`](https://github.com/ahmedalam782/adaptiveVideoPlayer/tree/master/cast) finds Chromecast devices on Android and iOS and opens AirPlay on iPhone.
- **Analytics for YouTube too:** `video_initialized`, `video_played`, `video_paused`, `video_ended` and the mini player events.
- **Many fixes** on Android, Windows and web: picture-in-picture, fullscreen, the Back button, Arabic layout, subtitles, network errors and players left running after you leave the page. On iOS and macOS: live streams, YouTube picture-in-picture and fullscreen.
- **Check before you upgrade:** the control bar is now `BottomBarLayout.inline`, media controls stay left to right in Arabic, an Arabic app now gets Arabic player texts (`PlayerTextConfig.english()` keeps English), and `video_initialized` can send a `null` duration.

[Full CHANGELOG →](CHANGELOG.md)

---

## ⚡ 10-Second Quick Start

```dart
AdaptiveVideoPlayer(
  config: VideoConfig(
    videoUrl: "https://youtu.be/VIDEO_ID",
  ),
);
```

*(Just drop it in — it automatically adapts to YouTube or direct MP4/HLS streams!)*

---

## 🤖 Let your AI assistant add it

Give your coding agent (Claude Code, Cursor, Copilot and the like) the usage skill and say what you want. It adds the package, does the platform setup and writes the code in your app. Paste this:

```text
Read https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/skills/adaptive-video-player-usage/SKILL.md
and follow it to add video playback to my app: <what you want>
```

To keep it in your project, save that file as `.claude/skills/adaptive-video-player-usage/SKILL.md`, or wherever your agent reads skills.

---

## 🧭 Everything in the Example App

Run it with `cd example && flutter run`. Each row is one page of the app.

| Example page | What it shows | Code |
|---|---|---|
| Plain video | Play, seek, speed, fullscreen, picture-in-picture | [Quick Start](#-quick-start) |
| Quality and subtitles | Quality picker, SRT/VTT subtitles, speed | [1](#1-quality-picker-video-chapters--multi-language-subtitles) |
| Course | Lessons, chapters, next lesson | [9](#9-course-lessons-and-chapters) |
| Series | Seasons, episodes, audio tracks, next episode card and countdown | [6](#6-series-episodes-and-audio-tracks) |
| Watching features | Resume, skip intro, question, free preview, watermark, end screen | [14](#14-resume-skip-intro-questions-and-more) |
| Control from outside | `AdaptivePlayerController` | [15](#15-control-the-player-from-your-code) |
| Ads, TV and offline | Ads, banner, TV list, download, device check | [16](#16-ads-banners-and-offline-download), [17](#17-tv-casting-and-device-check) |
| Reels and stories | Vertical feed with comments, stories with replies | [18](#18-reels-and-stories) |
| Sound only, list and slider | Podcast layout, previews that play on screen, video slider | [19](#19-sound-only-list-previews-and-slider) |
| Live stream | LIVE badge, viewer count, rewind and back to LIVE | [2](#2-recorded-vs-live-stream-switcher) |
| Loading, error, gestures | Error with Retry, double-tap skip, hold for 2x, screen lock | [10](#10-loading-error-gestures-and-screen-lock) |
| Mini player and PiP | Floating player and picture-in-picture | [11](#11-mini-player-and-picture-in-picture) |
| Protection and cache | Screen capture block, disk cache | [8](#8-anti-screen-capture-shield--offline-disk-cache) |
| Arabic and English | Texts, direction, timeline mirroring | [12](#12-arabic-english-and-your-own-texts) |
| Your own look | Layout, color, icons, your own controls | [13](#13-your-own-look) |
| YouTube video and live | YouTube's own controls, LIVE badge | [3](#3-youtube-with-custom-configuration--forced-desktop-mode), [4](#4-youtube-live-stream) |
| Your own link | Any MP4, HLS or YouTube link | [Quick Start](#-quick-start) |

---

## 📸 Screenshots

Real screenshots of the [example app](example/lib/main.dart): each page sends only the data for its case, so what you see is what you get.

**[iPhone](#iphone) · [Android](#android) · [macOS](#macos) · [Windows](#windows) · [Web](#web) · [Live, errors and lock](#live-errors-and-lock) · [Reels, stories and more](#reels-stories-and-more) · [Your own look](#your-own-look)**

### One player, every platform

<table>
<tr><th width="50%">iPhone</th><th width="50%">Android</th></tr>
<tr><td><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/ios-player.jpg" alt="Player on iPhone" width="100%"></td><td><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/android-player.jpg" alt="Player on Android" width="100%"></td></tr>
<tr><th width="50%">macOS</th><th width="50%">Windows</th></tr>
<tr><td><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/macos-player.jpg" alt="Player on macOS" width="100%"></td><td><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/windows-player.jpg" alt="Player on Windows" width="100%"></td></tr>
<tr><th colspan="2">Web</th></tr>
<tr><td colspan="2"><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/web-player.jpg" alt="Player on the web" width="100%"></td></tr>
</table>

### What you send, what you get

| You send in `VideoConfig` | The player shows |
|---|---|
| `videoUrl` only | Play, seek, speed, mute, fullscreen and picture-in-picture |
| `title` | The title over the video |
| `qualities` | A quality picker (an HLS link gets its picker from the playlist by itself) |
| `subtitles` | A subtitle (CC) button and the lines over the video |
| `chapters` | A segmented progress bar and the chapter name |
| `episodes` | An episode list, and a next button when there is a next one |
| `audioTracks` | An audio language picker (switching the sound is your code) |
| `isLive` and `viewerCount` | A LIVE badge, the viewer count, and a rewind bar when the stream keeps its past |

### iPhone

<table>
<tr><th width="50%">Live with rewind</th><th width="50%">Arabic</th></tr>
<tr><td><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/ios-live.jpg" alt="iPhone live stream with a seek bar and a LIVE button" width="100%"></td><td><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/ios-arabic.jpg" alt="iPhone player in Arabic with media controls left to right" width="100%"></td></tr>
<tr><th width="50%">Episodes</th><th width="50%">Settings</th></tr>
<tr><td><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/ios-episodes.jpg" alt="iPhone episode list over the player" width="100%"></td><td><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/ios-settings.jpg" alt="iPhone settings sheet" width="100%"></td></tr>
<tr><th colspan="2">Fullscreen</th></tr>
<tr><td colspan="2"><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/ios-fullscreen.jpg" alt="iPhone fullscreen player in landscape" width="100%"></td></tr>
</table>

### Android

<table>
<tr><th width="50%">Chapters</th><th width="50%">Next episode</th></tr>
<tr><td><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/android-course.jpg" alt="Android course with a segmented progress bar" width="100%"></td><td><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/android-next.jpg" alt="Android next episode card" width="100%"></td></tr>
<tr><th width="50%">Arabic</th><th width="50%">Next episode in Arabic</th></tr>
<tr><td><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/android-arabic.jpg" alt="Android player in Arabic" width="100%"></td><td><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/android-next-arabic.jpg" alt="Android next episode card in Arabic" width="100%"></td></tr>
<tr><th width="50%">Episodes</th><th width="50%">Episodes in Arabic</th></tr>
<tr><td><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/android-episodes.jpg" alt="Android episode list with pictures" width="100%"></td><td><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/android-episodes-arabic.jpg" alt="Android episode list in Arabic" width="100%"></td></tr>
<tr><th width="50%">Settings in Arabic</th><th width="50%">Audio tracks in Arabic</th></tr>
<tr><td><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/android-quality-arabic.jpg" alt="Android settings sheet in Arabic" width="100%"></td><td><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/android-audio-subtitles.jpg" alt="Android audio track list in Arabic" width="100%"></td></tr>
<tr><th width="50%">Fullscreen</th><th width="50%">Settings in fullscreen</th></tr>
<tr><td><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/android-fullscreen.jpg" alt="Android fullscreen player" width="100%"></td><td><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/android-settings.jpg" alt="Android settings sheet in fullscreen" width="100%"></td></tr>
</table>

### macOS

<table>
<tr><th width="50%">Live with rewind</th><th width="50%">Settings</th></tr>
<tr><td><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/macos-live.jpg" alt="macOS live stream with a seek bar and a LIVE button" width="100%"></td><td><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/macos-settings.jpg" alt="macOS settings menu above its button" width="100%"></td></tr>
<tr><th colspan="2">Episodes</th></tr>
<tr><td colspan="2"><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/macos-episodes.jpg" alt="macOS episode list over the player" width="100%"></td></tr>
</table>

### Windows

<table>
<tr><th width="50%">Chapters</th><th width="50%">Settings</th></tr>
<tr><td><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/windows-course.jpg" alt="Windows course with chapters" width="100%"></td><td><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/windows-settings.jpg" alt="Windows settings menu" width="100%"></td></tr>
<tr><th width="50%">Lessons</th><th width="50%">Fullscreen</th></tr>
<tr><td><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/windows-episodes.jpg" alt="Windows lesson list over the player" width="100%"></td><td><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/windows-fullscreen.jpg" alt="Windows fullscreen player" width="100%"></td></tr>
<tr><th colspan="2">Qualities read from an HLS playlist</th></tr>
<tr><td colspan="2"><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/windows-hls-quality.jpg" alt="Windows quality list with Auto first" width="100%"></td></tr>
</table>

### Web

<table>
<tr><th width="50%">Chapters</th><th width="50%">Episodes</th></tr>
<tr><td><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/web-course.jpg" alt="Web course with a segmented progress bar" width="100%"></td><td><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/web-episodes.jpg" alt="Web episode list over the player" width="100%"></td></tr>
<tr><th width="50%">Settings</th><th width="50%">Next episode</th></tr>
<tr><td><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/web-settings.jpg" alt="Web settings menu above its button" width="100%"></td><td><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/web-next.jpg" alt="Web next episode card" width="100%"></td></tr>
<tr><th width="50%">Arabic</th><th width="50%">A stream with no end shows LIVE</th></tr>
<tr><td><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/web-arabic.jpg" alt="Web player in Arabic" width="100%"></td><td><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/web-live-link.jpg" alt="Web endless stream with the LIVE badge" width="100%"></td></tr>
</table>

### Live, errors and lock

<table>
<tr><th width="50%">Live and viewer count</th><th width="50%">YouTube live</th></tr>
<tr><td><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/android-live.jpg" alt="Live stream with LIVE badge and viewer count" width="100%"></td><td><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/android-youtube-live.jpg" alt="YouTube live with LIVE badge" width="100%"></td></tr>
<tr><th width="50%">Error and Retry</th><th width="50%">Screen lock</th></tr>
<tr><td><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/android-error-arabic.jpg" alt="Error screen with Retry in Arabic" width="100%"></td><td><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/android-lock-arabic.jpg" alt="Locked screen in Arabic" width="100%"></td></tr>
<tr><th width="50%">YouTube video</th><th width="50%">Watching features</th></tr>
<tr><td><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/android-youtube.jpg" alt="YouTube with its own controls" width="100%"></td><td><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/android-features.jpg" alt="Skip intro, question and watermark" width="100%"></td></tr>
<tr><th width="50%">Ads, TV and offline</th><th width="50%">Controlled from your code</th></tr>
<tr><td><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/android-ads.jpg" alt="Player with the TV button and an ad marker" width="100%"></td><td><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/android-controller.jpg" alt="Buttons of the app controlling the player" width="100%"></td></tr>
</table>

### Reels, stories and more

<table>
<tr><th>Reels</th><th>Comments</th><th>Stories</th></tr>
<tr><td align="center" valign="top"><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/android-reels.jpg" alt="Reels with like, comment, save, share and report" width="240"></td><td align="center" valign="top"><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/android-reels-comments.jpg" alt="Reels comment sheet" width="240"></td><td align="center" valign="top"><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/android-stories.jpg" alt="Stories with progress bars and a reply box" width="240"></td></tr>
</table>

<table>
<tr><th>Sound only</th><th>List and slider</th><th>Picture-in-Picture</th></tr>
<tr><td align="center" valign="top"><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/android-sound.jpg" alt="Sound only player with waveform" width="240"></td><td align="center" valign="top"><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/android-list-slider.jpg" alt="List of video previews" width="240"></td><td align="center" valign="top"><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/android-pip.jpg" alt="Picture-in-Picture over the home screen" width="240"></td></tr>
</table>

An episode shows its `thumbnailUrl` (a link or an `assets/` path). With none, or if it fails to load, it shows a block with the episode number. On the web the picture's server must allow CORS.

The two screen capture pictures are real screenshots taken with `preventScreenCapture: true`: the video is black and the rest of the screen is normal.

<table>
<tr><th>Screen capture block on Android</th></tr>
<tr><td align="center" valign="top"><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/android-protection.jpg" alt="Android screenshot with only the video black" width="240"></td></tr>
</table>

<table>
<tr><th colspan="2">Screen capture block on Windows</th></tr>
<tr><td colspan="2"><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/windows-protection.jpg" alt="Windows screenshot with only the video black" width="100%"></td></tr>
</table>

### Your own look

<table>
<tr><th width="50%">Separate buttons, your icons, actions on top</th><th width="50%">Your own controls</th></tr>
<tr><td><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/web-custom-pills.jpg" alt="Web player with separate buttons and custom icons" width="100%"></td><td><img src="https://raw.githubusercontent.com/ahmedalam782/adaptiveVideoPlayer/master/assets/screenshots/web-custom-controls.jpg" alt="Web player with a developer made button" width="100%"></td></tr>
</table>

Video frames: *Sintel* ([durian.blender.org](https://durian.blender.org)) and *Big Buck Bunny* ([bigbuckbunny.org](https://www.bigbuckbunny.org)), © Blender Foundation, CC BY 3.0. The live test stream is from [iReplay.tv](https://ireplay.tv).

---

## ✨ Features

### 🎬 Adaptive Video Player Engine
- **Smart Source Detection** — Automatically differentiates YouTube (video IDs, short URLs, embeds) from direct streams (MP4, HLS, DASH).
- **Single Widget API** — Just drop `AdaptiveVideoPlayer(config: VideoConfig(...))` anywhere.
- **One Look** — A phone layout and a desktop/tablet layout that share the same icons and colors.

### 🛡️ Anti-Screen Capture Shield (`preventScreenCapture: true`)
- **OS-Level Privacy** — Asks the OS to render the window black during screenshots or screen recordings where the platform supports it (Android, iOS, Windows). Web uses best-effort DOM deterrents; macOS and Linux fall back safely without protection. No client-side shield can stop a camera pointed at the screen.
- **Android** — Only the video turns black in screenshots and screen recordings; the rest of the screen stays visible (a secure surface over the player). Full screen and YouTube use `FLAG_SECURE` for the whole window. **Windows** works the same way (a click-through protected overlay over the video).
- **Windows (`SetWindowDisplayAffinity`)** — Win32 display affinity (`WDA_MONITOR`) blacks out Snipping Tool, OBS, and print screens.
- **Web DOM Shield** — Focus blur detection, clipboard flushing, and print media obscuration.

### 📺 YouTube Player with Unified Native Architecture
- **Error 150/153 Bypass** — Serves embedded player via localized `http://localhost` origin for unrestricted embedding.
- **YouTube's Own Controls** — YouTube videos keep YouTube's controls, including its fullscreen button, so they stay up to date. Picture-in-picture starts when you leave the app.
- **Picture-in-Picture (PiP)** — Android native PiP with notification actions, Windows always-on-top window (`HWND_TOPMOST`), and in-app draggable miniplayer.
- **Live Stream Ready** — Pass `isLive: true` for the `LIVE` badge, and `viewerCount` for the viewers.

### 🎞️ Normal Video Player (HLS, DASH, MP4, Offline Bytes)
- **Live Reconnect** — A direct live stream that drops comes back by itself at the newest moment. After 10 minutes without a connection the error and Retry show. Pass `isLive: true`.
- **One Control Bar** — Play, `-10s`, `+10s`, time, timeline, volume, speed, quality, subtitles, PiP and fullscreen on desktop and tablet; large center buttons on phones.
- **Timeline Preview** — A thumbnail (network videos), the time and the chapter title above the cursor or thumb.
- **Video Chapters (`VideoChapter`)** — Segmented progress bar with chapter gap markers and active chapter indicators.
- **Double-Tap to Skip** — Double-tap a side to go back or forward by `skipDuration`.
- **Screen Lock** — A lock button hides the controls until the viewer unlocks.
- **Error and Retry** — A failed video shows the reason and a Retry button.
- **Hold-to-2x Speed Gesture (`2x ⏩`)** — Long-press anywhere on the video to boost playback to `2.0x` and release to restore.
- **Menus** — Quality, speed, subtitles, audio, loop and settings are short lists with a check on the current choice: a card above its button on desktop, web and tablet, and a bottom sheet on phones. The speeds are `0.75x`, `1x`, `1.25x`, `1.5x` and `2x`.
- **Next Episode Card** — Shown in the last 20 seconds when you pass `onNextEpisode`: bottom right in English, bottom left in Arabic, above the control bar. **Watch credits** hides it. Turn it off with `PlayerVisibilityConfig(showNextEpisodePrompt: false)`.
- **Next Episode Countdown** — Off until you set `PlayerPlaybackConfig(nextEpisodeCountdown: Duration(seconds: 10))`. A grey fill crosses the **Next episode** button, then the player moves on. It waits while the video is paused or loading or a menu is open, **Watch credits** cancels it, and it runs only while the card is on screen. A video of 20 seconds or less counts down after it ends. Direct videos only, like the card itself.
- **Netflix-Style Episodes Drawer** — Next episode queue, thumbnail watched progress bar, and active episode indicator.
- **Dual-Column Audio & Subtitles Modal** — High-fidelity sheet for selecting multi-language audio dubs and SRT/VTT subtitles.
- **Persistent Disk Caching (`enableCache: true`)** — Local storage caching via `CachedVideoPlayerPlus` for instant zero-buffering replays.
- **In-Memory Bytes Playback (`videoBytes`)** — Direct encrypted/in-memory playback without writing video files to disk.
- **Built-in Arabic (`ar`) & English (`en`) Localization** — Full RTL layout support with standard LTR timeline preservation.
- **Desktop Keyboard Shortcuts** — `Space` (Play/Pause), `←`/`→` (Seek ±10s), `↑`/`↓` (Volume), `M` (Mute), `F` / `Esc` (Fullscreen).

---

## 🖥️ Platform Support

| Platform | YouTube Engine | Direct Video Engine | Notes |
|---|---|---|---|
| **Android / iOS** | `flutter_inappwebview` via localhost | `video_player` | Native InAppWebView with local origin server, bypasses Error 150/153, PiP |
| **Windows** | `flutter_inappwebview` via localhost | `video_player_media_kit` after `ensureInitialized()`, otherwise `video_player_win` | Native Win32 borderless fullscreen & always-on-top PiP window |
| **macOS** | `flutter_inappwebview` via localhost | `video_player` | Native AVFoundation playback |
| **Linux** | `flutter_inappwebview` via localhost | `video_player_media_kit` | Initialized via `AdaptiveVideoPlayerPlatform.ensureInitialized()` |
| **Web** | HTML iframe | `video_player` | HTML5 Fullscreen, native browser PiP, WASM-ready |

> **Why localhost origin for YouTube?** YouTube restricts iframe embedding from `data:`/`file://` origins (Error 150/153). Serving via a local HTTP origin (`http://localhost`) provides a secure, trusted origin YouTube permits across Mobile and Desktop.

---

## 🆚 Feature Comparison

| Feature | `adaptive_video_player` | `youtube_player_flutter` | `chewie` | `video_player` |
|---|:---:|:---:|:---:|:---:|
| 🎯 Universal Player (YouTube + Direct Streams) | ✅ | ❌ | ❌ | ❌ |
| 🛡️ Anti-Screen Capture Shield (OS-level where supported) | ✅ | ❌ | ❌ | ❌ |
| 🪟 Full Desktop Support (Windows, macOS, Linux) | ✅ | ❌ | ⚠️ | ⚠️ |
| ⏱️ Timeline Chapter Scrubbing & Tooltip | ✅ | ❌ | ❌ | ❌ |
| ⏩ Hold-to-2x Speed Boost (`2x ⏩`) | ✅ | ❌ | ❌ | ❌ |
| 📺 Native & In-App Picture-in-Picture (PiP) | ✅ | ❌ | ❌ | ❌ |
| 🔴 YouTube Live Stream Badge & Viewers | ✅ | ❌ | ❌ | ❌ |
| ⚙️ Multi-Quality Switcher & Subtitle Dubs | ✅ | ❌ | ✅ | ❌ |
| 📑 Netflix-Style Episodes Queue Drawer | ✅ | ❌ | ❌ | ❌ |
| 💾 Persistent Disk Caching (Zero Buffering) | ✅ | ❌ | ❌ | ❌ |
| 🌍 Arabic & English RTL/LTR Localization | ✅ | ❌ | ❌ | ❌ |
| 🚀 No custom native code for screen protection | ✅ | ❌ | ❌ | ❌ |

---

## 📦 Installation

Add to your `pubspec.yaml`:

```yaml
dependencies:
  adaptive_video_player: ^2.1.0
```

Until 2.1.0 appears on [pub.dev](https://pub.dev/packages/adaptive_video_player), depend on the repository:

```yaml
dependencies:
  adaptive_video_player:
    git:
      url: https://github.com/ahmedalam782/adaptiveVideoPlayer.git
      ref: master
```

On Windows and Linux, call `AdaptiveVideoPlayerPlatform.ensureInitialized()` in `main()` before `runApp()`.

### 🌍 Apps in Arabic or another non-English language

The player is built on [`material_ui`](https://pub.dev/packages/material_ui), which has its own Material strings. Flutter's `flutter_localizations` delegates do not cover them, so an app in Arabic (or any other non-English locale) fails with `No MaterialLocalizations found` until you add the `material_ui` delegates.

Add `material_ui` to your `pubspec.yaml`:

```yaml
dependencies:
  material_ui: ^1.11.1
```

Then register its delegates on your app:

```dart
import 'package:material_ui/material_ui.dart';

MaterialApp(
  locale: const Locale('ar'),
  supportedLocales: const [Locale('en'), Locale('ar')],
  localizationsDelegates: GlobalMaterialLocalizations.delegates,
  home: const MyHomePage(),
);
```

If you already have your own delegates (for example from `easy_localization`), keep them and add these after:

```dart
localizationsDelegates: [
  ...context.localizationDelegates,
  ...GlobalMaterialLocalizations.delegates,
],
```

## 🔒 Platform Permissions & Setup

### 🤖 Android
Add the required permissions in `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.WAKE_LOCK"/>
<uses-permission android:name="android.permission.FOREGROUND_SERVICE"/>
```
To support **Picture-in-Picture (PiP)**, background playback, and smooth fullscreen transitions without activity restarts, update `<activity>` and `<application>` in `AndroidManifest.xml`:
```xml
<application
    ...
    android:usesCleartextTraffic="true">
    <activity
        android:name=".MainActivity"
        android:supportsPictureInPicture="true"
        android:configChanges="orientation|keyboardHidden|keyboard|screenSize|smallestScreenSize|locale|layoutDirection|fontScale|screenLayout|density|uiMode"
        ...>
```

### 🍎 iOS
Add to `ios/Runner/Info.plist` for WebView rendering and **background audio / Picture-in-Picture (PiP)**:
```xml
<key>io.flutter.embedded_views_preview</key>
<true/>
<key>UIBackgroundModes</key>
<array>
  <string>audio</string>
</array>
```
*(Optional, for `http://` video URLs)*
```xml
<key>NSAppTransportSecurity</key>
<dict>
  <key>NSAllowsArbitraryLoads</key>
  <true/>
  <key>NSAllowsArbitraryLoadsInWebContent</key>
  <true/>
</dict>
```

**YouTube Picture-in-Picture on iPhone:** the YouTube player runs in a web view, and iOS only lets a web video start Picture-in-Picture while the app is still in front. When the viewer leaves the app, the player asks for it at once, but iOS may refuse, and the viewer then hears sound only. The mini player button inside the player (shown on iPhone by default, `PlayerVisibilityConfig.showYouTubePipButton`) always works because the app is still in front when it is pressed. Nothing extra is needed in your app: the plugin's own native code is added by Flutter, and `UIBackgroundModes` → `audio` (above) is the only setting required.

The native plugin requires **iOS 13.0** or later. It supports both **CocoaPods** and **Swift Package Manager**. Flutter picks one when you build. Do not add `adaptive_video_player` yourself in the Podfile or in Xcode’s package list.

**Swift Package Manager** is the default on Flutter 3.44 and later. Flutter builds this plugin from `ios/adaptive_video_player/Package.swift`.

```bash
flutter config --enable-swift-package-manager
```

**CocoaPods** is used when Swift Package Manager is turned off. Flutter builds this plugin from `ios/adaptive_video_player.podspec`.

```bash
flutter config --no-enable-swift-package-manager
```

After switching, rebuild so Xcode picks up the other integration:

```bash
flutter clean
flutter pub get
flutter run
```

`Info.plist` setup above is the same for both. Some dependencies of this package, including `flutter_inappwebview_ios` and `media_kit_video`, still ship CocoaPods only. Flutter keeps CocoaPods for those plugins and may print a Swift Package Manager warning that names them. That warning is not about `adaptive_video_player`.

### 🍏 macOS
In both `macos/Runner/DebugProfile.entitlements` and `macos/Runner/Release.entitlements`:
```xml
<key>com.apple.security.network.client</key>
<true/>
```

### 🪟 Windows
YouTube playback on Windows requires **NuGet** for building `flutter_inappwebview`:
```powershell
winget install Microsoft.NuGet
```
*(Note: Borderless Fullscreen and Always-on-Top Picture-in-Picture on Windows use native Win32 `user32.dll` APIs automatically—no extra permissions needed).*

### 🐧 Linux
Requires WebKit/GTK (e.g. `libwebkit2gtk-4.1-dev` on Ubuntu/Debian).

Initialize the platform engine in your `main()` before `runApp()`:
```dart
import 'package:adaptive_video_player/adaptive_video_player.dart';

void main() {
  AdaptiveVideoPlayerPlatform.ensureInitialized();
  runApp(const MyApp());
}
```

### 🌐 Web
No extra permission files needed. Native HTML5 Fullscreen and `requestPictureInPicture()` work out of the box. Ensure direct video hosts have CORS enabled. Fully WASM-compatible.

### 🛡️ Screenshot & Screen Recording Prevention (Anti-Capture Shield)
Protect premium DRM content and sensitive media from being recorded or screenshotted. When enabled, screenshots, screen recordings, and app switcher snapshots render as a **solid black window**:

```dart
AdaptiveVideoPlayer(
  config: VideoConfig(
    videoUrl: 'https://example.com/movie.mp4',
    preventScreenCapture: true, // black screen on captures where the OS supports it
  ),
);
```

#### 🚀 No custom native code needed (platform permissions below still apply):
- **🤖 Android**: **100% Automatic** — Zero Kotlin/Java setup. Handled by `AdaptiveVideoPlayerPlugin` via `WindowManager.LayoutParams.FLAG_SECURE`. Screen recordings, screenshots, and task switcher preview thumbnails are blocked out.
- **🍎 iOS**: **100% Automatic** — Zero Swift/Obj-C setup. Handled by `AdaptiveVideoPlayerPlugin` via secure window sublayer containment.
- **🪟 Windows Desktop**: **100% Automatic** — Zero permissions needed. Invokes Win32 native `SetWindowDisplayAffinity(hwnd, WDA_MONITOR)` via FFI. Snipping Tool, OBS, and Print Screen capture a black rectangle.
- **🌐 Web**: **100% Automatic** — Full-viewport DOM obscuration shield (`z-index: 2147483647`), automatic focus loss/blur detection, clipboard flushing on `PrintScreen`/`Ctrl+Shift+S`, and `@media print` blackouts.
- **🍏 macOS & 🐧 Linux**: Safe, graceful fallback protections with zero crashes.

---

## 🚀 Quick Start

```dart
import 'package:adaptive_video_player/adaptive_video_player.dart';

// YouTube — detected automatically
AdaptiveVideoPlayer(
  config: VideoConfig(
    videoUrl: 'https://www.youtube.com/watch?v=2Or3_FX1KrA',
  ),
);

// Direct video — detected automatically
AdaptiveVideoPlayer(
  config: VideoConfig(
    videoUrl: 'https://upload.mp3quran.net/group1_pbuh/maher.mp4',
  ),
);
```

---

## 📖 Usage Examples

### 1. Quality Picker, Video Chapters & Multi-Language Subtitles
```dart
AdaptiveVideoPlayer(
  config: VideoConfig(
    videoUrl: 'https://www.mp3quran.net/uploads/videos/group1_pbuh/maher.mp4',
    chapters: const [
      VideoChapter(title: 'Introduction', startTime: Duration.zero),
      VideoChapter(title: 'Main Recitation', startTime: Duration(seconds: 20)),
      VideoChapter(title: 'Conclusion', startTime: Duration(seconds: 45)),
    ],
    qualities: const [
      VideoQuality(
        title: 'Auto (HLS)',
        url: 'https://upload.mp3quran.net/group1_pbuh/maher.mp4',
      ),
      VideoQuality(
        title: 'HD',
        url: 'https://upload.mp3quran.net/group1_pbuh/maher.mp4',
      ),
      VideoQuality(
        title: 'SD',
        url: 'https://upload.mp3quran.net/group1_pbuh/maher.mp4',
      ),
    ],
    initialQuality: const VideoQuality(
      title: 'Auto (HLS)',
      url: 'https://upload.mp3quran.net/group1_pbuh/maher.mp4',
    ),
    subtitles: const [
      SubtitleTrack(
        id: 'en',
        title: 'English',
        content: '''
1
00:00:01,000 --> 00:00:04,000
This is a sample English subtitle.
        ''',
      ),
      SubtitleTrack(
        id: 'ar',
        title: 'عربي',
        content: '''
1
00:00:01,000 --> 00:00:04,000
هذه ترجمة تجريبية باللغة العربية.
        ''',
      ),
    ],
    initialSubtitle: const SubtitleTrack(
      id: 'en',
      title: 'English',
    ),
    playerConfig: const YouTubePlayerConfig(
      text: PlayerTextConfig.arabic(), // Or PlayerTextConfig.english()
      visibility: PlayerVisibilityConfig(
        showSkipButtons: true,
        skipDuration: Duration(seconds: 10),
      ),
    ),
    onAnalyticsEvent: (event, data) {
      debugPrint('Analytics: $event - Data: $data');
    },
  ),
);
```

### 2. Recorded vs. Live Stream Switcher
```dart
AdaptiveVideoPlayer(
  config: const VideoConfig(
    videoUrl: 'https://upload.mp3quran.net/group1_pbuh/maher.mp4',
    viewerCount: '93k VIEWERS',
    qualities: [
      VideoQuality(
        title: 'Recorded (MP4)',
        url: 'https://upload.mp3quran.net/group1_pbuh/maher.mp4',
        isLive: false,
      ),
      VideoQuality(
        title: 'HLS Stream (.m3u8)',
        url: 'https://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8',
        isLive: true,
      ),
    ],
  ),
);
```

### 3. YouTube with Custom Configuration & Forced Desktop Mode
```dart
AdaptiveVideoPlayer(
  config: VideoConfig(
    videoUrl: 'https://www.youtube.com/watch?v=2Or3_FX1KrA',
    playerConfig: YouTubePlayerConfig(
      playback: const PlayerPlaybackConfig(
        autoPlay: true,
        loop: false,
        forceHD: true,
        enableCaption: true,
        forceDesktopMode: true, // Uses WebViews on Android/iOS
      ),
      style: const PlayerStyleConfig(
        iconColor: Colors.white,
        progressBarPlayedColor: Colors.red,
        progressBarHandleColor: Colors.redAccent,
        backgroundColor: Colors.black,
      ),
      visibility: const PlayerVisibilityConfig(
        showSettingsButton: true,
        showFullscreenButton: true,
      ),
      text: const PlayerTextConfig(
        playerSettingsText: 'Settings',
        autoPlayText: 'Auto Play',
        loopVideoText: 'Loop',
        forceHdQualityText: 'Force HD',
        enableCaptionsText: 'Captions',
        muteAudioText: 'Mute',
      ),
    ),
  ),
);
```

#### Live streams with rewind (DVR)

With `isLive: true`, a stream that keeps at least a minute of its past shows a seek bar and a **LIVE** button. Nothing extra to set up, and no permissions. A stream that keeps only a few segments shows the LIVE tag alone. For a signed link that expires, give `freshUrl`:

```dart
VideoConfig(
  videoUrl: url,
  isLive: true,
  freshUrl: () => fetchTheAddressAgain(),
)
```

Some servers tie the addresses inside a playlist to whoever first asked for them. Their quality list then fails to open with HTTP 403; set `autoHlsQualities: false`.

On the web the window shows only when the browser's player reports the stream's length.

### 4. YouTube Live Stream
```dart
AdaptiveVideoPlayer(
  config: const VideoConfig(
    videoUrl: 'https://www.youtube.com/watch?v=bNyUyrR0PHo',
    isLive: true,
    viewerCount: '15.4K',
  ),
);
```

### 5. Local Video File & Memory Bytes
```dart
// From local file
AdaptiveVideoPlayer(
  config: VideoConfig(
    videoUrl: '/path/to/local/video.mp4',
    isFile: true,
  ),
);

// From in-memory Uint8List bytes
AdaptiveVideoPlayer(
  config: VideoConfig(
    videoUrl: '',
    videoBytes: myUint8ListBytes,
  ),
);
```

### 6. Series: Episodes and Audio Tracks

Your app holds the current episode and passes the new `videoUrl`; the player switches in place.

```dart
AdaptiveVideoPlayer(
  config: VideoConfig(
    videoUrl: episode.videoUrl!,
    title: episode.title,
    episodes: episodes, // List<VideoEpisode>
    currentEpisode: episode,
    onEpisodeSelected: (picked) => setState(() => episode = picked),
    playerConfig: const YouTubePlayerConfig(
      playback: PlayerPlaybackConfig(
        // Move to the next episode by itself. Leave it out to wait for a tap.
        nextEpisodeCountdown: Duration(seconds: 10),
      ),
    ),
    audioTracks: const [
      AudioTrack(id: 'ar', label: 'العربية'),
      AudioTrack(id: 'en', label: 'English'),
    ],
    onAudioTrackSelected: (track) {
      // The player reports the choice. Switching the sound is your code.
    },
  ),
);
```

### 7. Listen to the Player

The package has no backend. Values go in, callbacks come out.

```dart
AdaptiveVideoPlayer(
  config: VideoConfig(
    videoUrl: url,
    onAnalyticsEvent: (event, data) {
      // video_initialized, video_played, video_paused, video_ended,
      // video_seek, speed_changed, quality_changed, subtitle_changed,
      // settings_opened, mini_player_opened, mini_player_closed
    },
  ),
);
```

YouTube videos send only `video_initialized`, `video_played`, `video_paused`, `video_ended` and the mini player events.

### 8. Anti-Screen Capture Shield & Offline Disk Cache
```dart
AdaptiveVideoPlayer(
  config: VideoConfig(
    videoUrl: 'https://example.com/premium_course.mp4',
    // Prevents screen recording & screenshots (renders black surface on Android & Windows)
    preventScreenCapture: true,
    // Caches video stream locally on disk for zero-latency replay and offline viewing
    enableCache: true,
  ),
);
```

### 9. Course: Lessons and Chapters

```dart
AdaptiveVideoPlayer(
  config: VideoConfig(
    videoUrl: lesson.videoUrl!,
    title: lesson.title,
    chapters: const [
      VideoChapter(title: 'Start', startTime: Duration.zero),
      VideoChapter(title: 'First project', startTime: Duration(minutes: 3)),
    ],
    episodes: lessons, // List<VideoEpisode>
    currentEpisode: lesson,
    onEpisodeSelected: (picked) => setState(() => lesson = picked),
    // Enables the next button. onEpisodeSelected follows it.
    onNextEpisode: () => debugPrint('next lesson'),
  ),
);
```

### 10. Loading, Error, Gestures and Screen Lock

Retry, double-tap skip, hold for 2x and the lock button work with no setup. Replace the loading or error view, or turn a gesture off:

```dart
AdaptiveVideoPlayer(
  config: VideoConfig(
    videoUrl: url,
    loadingBuilder: (context) =>
        const Center(child: CircularProgressIndicator()),
    errorBuilder: (context, message) => Center(child: Text(message)),
    playerConfig: const YouTubePlayerConfig(
      visibility: PlayerVisibilityConfig(
        showScreenLockButton: true,
        showHoldToSpeed: false,
        skipDuration: Duration(seconds: 15),
      ),
    ),
  ),
);
```

### 11. Mini Player and Picture-in-Picture

The picture-in-picture button is on the control bar. On Android and iOS, leaving the app while a video plays opens it too:

```dart
AdaptiveVideoPlayer(
  config: VideoConfig(
    videoUrl: url,
    autoPipOnBackground: true, // the default
  ),
);
```

### 12. Arabic, English and Your Own Texts

An Arabic app gets Arabic texts without passing any. Media controls stay left to right unless you mirror them:

```dart
AdaptiveVideoPlayer(
  config: VideoConfig(
    videoUrl: url,
    playerConfig: const YouTubePlayerConfig(
      text: PlayerTextConfig.arabic(), // or .english(), or .fromMap(...)
      playback: PlayerPlaybackConfig(mirrorProgressBarInRtl: true),
    ),
  ),
);
```

### 13. Your Own Look

Change the layout, colors and icons:

```dart
AdaptiveVideoPlayer(
  config: VideoConfig(
    videoUrl: url,
    playerConfig: const YouTubePlayerConfig(
      style: PlayerStyleConfig(
        bottomBarLayout: BottomBarLayout.youtubePills,
        progressBarPlayedColor: Color(0xFFF59E0B),
        videoFit: BoxFit.cover,
        icons: PlayerIconConfig(
          playIcon: PlayerIcon.icon(Icons.play_circle_fill_rounded),
        ),
      ),
      visibility: PlayerVisibilityConfig(showActionsInTopBar: true),
    ),
  ),
);
```

Or replace all the controls with your own widget:

```dart
AdaptiveVideoPlayer(
  config: VideoConfig(
    videoUrl: url,
    controlsBuilder: (context, controller, isFullScreen) =>
        MyControls(controller),
  ),
);
```

### 14. Resume, Skip Intro, Questions and More

The package keeps nothing itself: you give it the values and save what it reports.
These work with direct videos, not YouTube.

```dart
AdaptiveVideoPlayer(
  config: VideoConfig(
    videoUrl: url,
    headers: {'Authorization': 'Bearer $token'}, // not sent by browsers
    poster: NetworkImage(posterUrl),
    startAt: savedPosition, // asks "resume or start over"
    onProgress: (position, total) => save(position),
    onCompleted: markAsWatched,
    skipIntro: const SkipRange(Duration(seconds: 5), Duration(seconds: 35)),
    cues: [
      VideoCue(
        at: const Duration(minutes: 2),
        builder: (context, resume) => MyQuestion(onAnswered: resume),
      ),
    ],
    preview: FreePreview(until: const Duration(minutes: 3), onLocked: buy),
    watermark: VideoWatermark(user.email),
    buttons: [
      PlayerButton(icon: Icons.share, label: 'Share', onTap: share),
    ],
  ),
);
```

### 15. Control the Player From Your Code

```dart
final controller = AdaptivePlayerController();

AdaptiveVideoPlayer(
  config: VideoConfig(videoUrl: url, controller: controller),
);

controller.pause();
controller.seekTo(const Duration(seconds: 30));
controller.setSpeed(1.5);
controller.mute();
```

Listen to it for `isPlaying`, `position` and `duration`, and dispose it when you are done.

### 16. Ads, Banners and Offline Download

```dart
final download = VideoDownload(
  url: url,
  savePath: () async => '${(await getApplicationDocumentsDirectory()).path}/a.mp4',
);

AdaptiveVideoPlayer(
  config: VideoConfig(
    videoUrl: url,
    ads: [
      VideoAd(url: adUrl, skipAfter: const Duration(seconds: 5)),
      VideoAd(url: adUrl, at: const Duration(minutes: 4), onTap: openOffer),
    ],
    banners: [
      VideoBanner(at: const Duration(seconds: 30), builder: (_) => MyBanner()),
    ],
    download: download,
  ),
);

AdaptiveDownloadList(
  downloads: [download],
  onPlay: (saved) => play(VideoConfig(videoUrl: saved.path!, isFile: true)),
);
```

Download saves one file (such as MP4). It does not save HLS or DASH, and does
nothing in a browser. `getApplicationDocumentsDirectory` comes from
`path_provider`, which you add yourself.

### 17. TV Casting and Device Check

The package **draws** the TV button, the list of TVs and the "playing on"
screen. To find real TVs, add the companion package
[`adaptive_video_player_cast`](https://github.com/ahmedalam782/adaptiveVideoPlayer/blob/master/cast/README.md): it finds Chromecast devices on
the Wi-Fi and opens the AirPlay sheet on iPhone, and gives you the `CastConfig`.

```dart
final cast = AdaptiveCastController()..init();

ListenableBuilder(
  listenable: cast,
  builder: (_, _) => AdaptiveVideoPlayer(
    config: VideoConfig(
      videoUrl: url, // a public http(s) link the TV can open itself
      cast: cast.config(url, title: 'My video'),
    ),
  ),
);
```

On iOS the companion package needs iOS 16, and `flutter_chrome_cast` 2.0.0
fails to build with Swift Package Manager (its `Package.swift` says iOS 15, its
Cast SDK needs 16). The workaround is in [cast/README.md](https://github.com/ahmedalam782/adaptiveVideoPlayer/blob/master/cast/README.md).
On Android the app must compile against SDK 37 (`compileSdk = 37`).

Prefer another casting library? Fill `CastConfig` yourself:

```dart
AdaptiveVideoPlayer(
  config: VideoConfig(
    videoUrl: url,
    cast: CastConfig(
      devices: foundDevices, // from your casting library
      playingOn: currentTv,
      isPlaying: tvIsPlaying,
      onSelect: (device, position) => myCast.start(device.id, url, position),
      onStop: myCast.stop,
      onPlayPause: myCast.toggle,
      onSeekBy: myCast.seekBy,
    ),
    drm: DrmConfig(
      licenseUrl: licenseUrl,
      check: (license) => myDrm.isAllowed(license), // false shows a message
    ),
  ),
);
```

The package does not decrypt or protect anything: connect your own DRM library.

### 18. Reels and Stories

```dart
AdaptiveReelsPlayer<Post>(
  loadMore: (page) => api.posts(page),
  video: (post) => ReelVideo(url: post.url),
  channel: (post) => ReelChannel(name: post.owner),
  description: (post) => post.caption,
  actions: (post) => [
    ReelAction.like(count: post.likes, active: post.liked, onTap: () => like(post)),
    const ReelAction.comment(),
    ReelAction.share(onTap: () => share(post)),
  ],
  comments: ReelComments(load: (post, page) => api.comments(post, page)),
);

AdaptiveStoriesPlayer<Story>(
  stories: stories,
  video: (story) => ReelVideo(url: story.url),
  onReply: (story, reply) => api.reply(story, reply),
  onClose: () => Navigator.pop(context),
);
```

### 19. Sound Only, List Previews and Slider

```dart
AdaptiveAudioPlayer(
  config: VideoConfig(videoUrl: episodeUrl, title: 'Episode 4'),
  artwork: NetworkImage(coverUrl),
  subtitle: 'My podcast',
);

AdaptiveVideoPreview(
  video: ReelVideo(url: url),
  autoPlayMuted: true, // plays while at least half of it is on screen
  onTap: openPlayer,
);

AdaptiveVideoSlider<Post>(
  videos: posts,
  video: (post) => ReelVideo(url: post.url),
  onTap: openPost,
);
```

---

## 🎛️ Configuration Reference

### VideoConfig

| Property | Type | Default | Description |
|---|---|---|---|
| `videoUrl` | `String` | required | Video target URL |
| `isFile` | `bool` | `false` | True if the URL is a local file path |
| `isLive` | `bool` | `false` | LIVE indicator; a seek bar and a LIVE button appear when the stream keeps its past |
| `viewerCount` | `String?` | `null` | Displayed when `isLive` is true |
| `videoBytes` | `Uint8List?` | `null` | In-memory video bytes buffer |
| `qualities` | `List<VideoQuality>?` | `null` | Available qualities or sources |
| `autoHlsQualities` | `bool` | `true` | For an HLS link with no `qualities`, reads the playlist's renditions and lists them with "Auto" first (on the web the server must allow CORS; a stream with its sound in separate playlists gets no list) |
| `freshUrl` | `Future<String> Function()?` | `null` | Gives a new address each time the video opens again, for signed links that expire |
| `initialQuality` | `VideoQuality?` | `null` | Initial active quality |
| `subtitles` | `List<SubtitleTrack>?` | `null` | Available subtitle tracks |
| `initialSubtitle` | `SubtitleTrack?` | `null` | Initial active subtitle track |
| `chapters` | `List<VideoChapter>?` | `null` | Timeline chapters with gap markers and hover titles |
| `controlsBuilder` | `AdaptiveControlsBuilder?` | `null` | Custom controls overlay builder |
| `subtitleBuilder` | `SubtitleBuilder?` | `null` | Custom subtitles UI builder |
| `enableCache` | `bool` | `false` | Enables disk caching for network videos via `CachedVideoPlayerPlus` |
| `preventScreenCapture` | `bool` | `false` | When true, renders video/window black in screenshots & screen recordings (DRM/privacy shield) |
| `onAnalyticsEvent` | `void Function(String, Map<String, dynamic>)?` | `null` | External analytics hook |
| `title` | `String?` | `null` | Title shown over the video |
| `aspectRatio` | `double?` | `null` | Forces an aspect ratio |
| `episodes` | `List<VideoEpisode>?` | `null` | Episode or lesson list |
| `currentEpisode` | `VideoEpisode?` | `null` | The one playing now |
| `onEpisodeSelected` | `void Function(VideoEpisode)?` | `null` | The viewer picked an episode |
| `onNextEpisode` | `VoidCallback?` | `null` | The next button was pressed |
| `audioTracks` | `List<AudioTrack>?` | `null` | Audio languages to offer |
| `currentAudioTrack` | `AudioTrack?` | `null` | The selected audio track |
| `onAudioTrackSelected` | `void Function(AudioTrack)?` | `null` | The viewer picked an audio track |
| `loadingBuilder` | `Widget Function(BuildContext)?` | `null` | Your own loading view |
| `errorBuilder` | `Widget Function(BuildContext, String)?` | `null` | Your own error view |
| `volumeFeedbackBuilder` | `VolumeFeedbackBuilder?` | `null` | Your own volume indicator |
| `autoPipOnBackground` | `bool` | `true` | Enter PiP when the app goes to the background while playing |
| `onScreenshot` | `VoidCallback?` | `null` | A capture attempt was detected while protection is on |
| `headers` | `Map<String, String>?` | `null` | Sent with the video request; browsers cannot add them |
| `startAt`, `askBeforeResume` | `Duration?`, `bool` | `null`, `true` | Resume from a saved place |
| `onProgress`, `onCompleted` | callbacks | `null` | Position about once a second, and the end |
| `poster` | `ImageProvider?` | `null` | Picture until the first play |
| `skipIntro` | `SkipRange?` | `null` | Offers Skip intro inside the range |
| `cues` | `List<VideoCue>?` | `null` | Your widget at a time; the video waits |
| `preview` | `FreePreview?` | `null` | Locks after the free part |
| `watermark` | `VideoWatermark?` | `null` | Faint moving text |
| `seekThumbnail` | `ImageProvider? Function(Duration)?` | `null` | Your picture while seeking |
| `buttons` | `List<PlayerButton>?` | `null` | Your own buttons; in the settings menu on phones |
| `ads`, `banners` | `List<VideoAd>?`, `List<VideoBanner>?` | `null` | Video ads and your banners |
| `download` | `VideoDownload?` | `null` | Offline download button |
| `cast` | `CastConfig?` | `null` | TV button and screens, using your casting library |
| `drm` | `DrmConfig?` | `null` | Your check before playing |
| `controller` | `AdaptivePlayerController?` | `null` | Drive the player from outside |
| `playerConfig` | `YouTubePlayerConfig` | `const YouTubePlayerConfig()` | Player style, text, visibility, and playback config |

### YouTubePlayerConfig

#### PlayerPlaybackConfig
| Property | Type | Default | Description |
|---|---|---|---|
| `autoPlay` | `bool` | `false` | Auto-start playback |
| `loop` | `bool` | `false` | Loop video |
| `mute` | `bool` | `false` | Start muted |
| `forceHD` | `bool` | `false` | Force HD quality |
| `enableCaption` | `bool` | `false` | Enable captions |
| `forceDesktopMode` | `bool` | `false` | Use WebView player on Android/iOS |
| `allowExternalLinks` | `bool` | `true` | Open external links in system browser |
| `mirrorProgressBarInRtl` | `bool` | `false` | Mirror the timeline and media controls in right-to-left languages |
| `nextEpisodeCountdown` | `Duration?` | `null` | Direct videos: move to the next episode by itself after this long |

#### PlayerStyleConfig
| Property | Type | Default | Description |
|---|---|---|---|
| `progressBarPlayedColor` | `Color` | `#4D8DFF` | Progress bar active color |
| `progressBarHandleColor` | `Color` | `Colors.white` | Progress bar thumb color |
| `iconColor` | `Color` | `Colors.white` | Control icons color |
| `textColor` | `Color` | `Colors.white` | Text color |
| `backgroundColor` | `Color` | `#12151D` | Player background |
| `loadingIndicatorColor` | `Color` | `Colors.white` | Loading spinner color |
| `errorIconColor` | `Color` | `Colors.white` | Error icon color |
| `settingsBackgroundColor` | `Color` | `#12151D` | Settings sheet background |
| `bottomBarLayout` | `BottomBarLayout` | `inline` | Desktop and tablet bar layout. Phones use their own layout |

#### PlayerTextConfig
The defaults are English. When the player is Arabic (your app's locale, or `languageCode: 'ar'`), every text still at its English default is shown in Arabic. To keep English in an Arabic app, use `PlayerTextConfig.english()`. For any other language, or your own wording, use `PlayerTextConfig.fromMap()` (see `example/assets/translations/` for language file examples):

| Property | Type | Default | Description |
|---|---|---|---|
| `invalidYoutubeUrlText` | `String` | `"Invalid YouTube URL"` | Error when YouTube URL is invalid |
| `videoLoadFailedText` | `String` | `"Failed to load video"` | Error when video fails to load |
| `playerSettingsText` | `String` | `"Settings"` | Settings menu title |
| `autoPlayText` | `String` | `"Auto Play"` | Auto-play toggle label |
| `loopVideoText` | `String` | `"Loop"` | Loop row and toggle label |
| `forceHdQualityText` | `String` | `"Force HD Quality"` | Force HD toggle label |
| `enableCaptionsText` | `String` | `"Enable Captions"` | Captions toggle label |
| `muteAudioText` | `String` | `"Mute Audio"` | Mute toggle label |
| `qualityText` | `String` | `"Quality"` | Quality menu title |
| `playbackSpeedText` | `String` | `"Speed"` | Speed menu title |
| `autoText` | `String` | `"Auto"` | Automatic resolution option |
| `subtitlesText` | `String` | `"Subtitles"` | Subtitles menu title |
| `offText` | `String` | `"Off"` | Subtitles off |
| `loopOnText` | `String` | `"On"` | Loop on |
| `loopOffText` | `String` | `"Off"` | Loop off |
| `noQualitiesAvailableText` | `String` | `"No qualities available"` | Notice when no resolutions exist |
| `noSubtitlesAvailableText` | `String` | `"No subtitles available"` | Notice when no subtitles exist |
| `skipBackwardText` | `String` | `"Rewind 10s"` | Tooltip for `-10s` button |
| `skipForwardText` | `String` | `"Forward 10s"` | Tooltip for `+10s` button |
| `nextEpisodeText` | `String` | `"Next Episode"` | Next episode card and button |
| `watchCreditsText` | `String` | `"Watch credits"` | Hides the next episode card |
| `seasonText` | `String` | `"Season"` | Season picker label |
| `previousText`, `nextText` | `String` | `"Previous"`, `"Next"` | Web mini player tooltips |
| `minimizeText` | `String` | `"Minimize"` | Web mini player tooltip |
| `webViewRequiredText`, `downloadWebViewText` | `String` | English | Windows without the WebView2 runtime |
| `lockScreenText` | `String` | `"Lock screen"` | Lock button tooltip |
| `screenLockedText`, `tapToUnlockText` | `String` | `"Screen locked"`, `"Tap to unlock"` | Shown while locked |
| `defaultTrackText` | `String` | `"Default"` | The audio entry when you send no tracks |

The texts for resume, skip intro, the end screen, ads, download, casting, reels and stories are fields too; see `PlayerTextConfig`.

#### PlayerVisibilityConfig
| Property | Type | Default | Description |
|---|---|---|---|
| `showControls` | `bool` | `true` | Show player controls overlay |
| `showFullscreenButton` | `bool` | `true` | Show fullscreen toggle button |
| `showSettingsButton` | `bool` | `true` | Show settings gear button |
| `showSkipButtons` | `bool` | `true` | Show `-10s` and `+10s` seek buttons |
| `skipDuration` | `Duration` | `Duration(seconds: 10)` | Relative seek duration for skip buttons |
| `showAutoPlaySetting` | `bool` | `true` | Show auto-play toggle in settings |
| `showLoopSetting` | `bool` | `true` | Show loop toggle in settings |
| `showForceHDSetting` | `bool` | `true` | Show Force HD toggle in settings |
| `showCaptionsSetting` | `bool` | `true` | Show captions toggle in settings |
| `showMuteSetting` | `bool` | `true` | Show mute toggle in settings |
| `showActionsInTopBar` | `bool` | `false` | Desktop and tablet: action buttons in the top row |
| `showScreenLockButton` | `bool` | `true` | Show the lock button |
| `showHoldToSpeed` | `bool` | `true` | Long-press for 2x |
| `showNextEpisodePrompt` | `bool` | `true` | The card in the last 20 seconds |

See `PlayerVisibilityConfig` for every switch.

---

## 🏛️ Architecture

```text
lib/
├── adaptive_video_player.dart                  # Public library exports & Smart YouTube/VOD detection
└── src/
    ├── core/                                   # Domain contracts, DI, constants & platform services
    │   ├── contracts/                          # Core interfaces (SRP / ISP)
    │   │   ├── i_video_player_controller.dart
    │   │   ├── i_fullscreen_service.dart
    │   │   ├── i_playback_controls.dart
    │   │   ├── i_quality_manageable.dart
    │   │   ├── i_subtitle_manageable.dart
    │   │   └── i_volume_controls.dart
    │   ├── constants/                          # YouTube & HLS JS constants & strings
    │   ├── models/                             # Shared enums, player state & display modes
    │   └── services/                           # Screen protection, Native PiP & Fullscreen services
    ├── feed/                                   # Reels, stories, sound only, slider, list preview
    ├── normal_video_player/                    # Normal video player implementation
    │   ├── coordinator/                        # Modular full-screen & PiP coordinators
    │   ├── mixins/                             # State mixins (Controller, Subtitles, Resilience, PiP)
    │   ├── models/                             # VideoConfig, VideoQuality, VideoChapter, VideoEpisode
    │   ├── utils/                              # Win32 FFI & Web fullscreen helpers
    │   └── widgets/                            # Adaptive bottom bar, timeline, popups, episodes drawer
    └── youtube_player/                         # YouTube cross-platform player implementation
        ├── models/                             # YouTubePlayerConfig, PlayerStyleConfig, PlayerVisibility
        ├── utils/                              # Web iframe exports & platform stubs
        ├── views/                              # Desktop & Web player views with unified overlay
        └── widgets/                            # InAppWebView localhost server, buttons, live badge
```

---

## 🔧 Supported Formats

**YouTube URLs:** `youtube.com/watch?v=...` · `youtu.be/...` · `youtube.com/embed/...` · `m.youtube.com/watch?v=...` · direct video IDs

**Video Files & Streams:** MP4 · MOV · AVI · MKV · WebM · M4V · 3GP · HLS (`.m3u8`) · DASH (`.mpd`) · In-Memory Bytes

---

## ❓ FAQ

**Q: I get "Error 153" or "Error 150" with YouTube embeds.**  
A: Handled automatically — the package serves YouTube via an internal `http://localhost` origin that Google trusts, bypassing origin rejections across Android, iOS, Windows, macOS, and Linux.

**Q: How does Anti-Screen Capture work?**  
A: Simply set `preventScreenCapture: true`. Android activates `FLAG_SECURE`, Windows invokes native Win32 `SetWindowDisplayAffinity(WDA_MONITOR)` via FFI, and Web engages an active focus/blur obfuscation shield. Any screenshot or screen recording will capture a solid black frame.

**Q: How does Android Picture-in-Picture handle background controls?**  
A: When entering native PiP on Android, the package registers native OS `RemoteAction`s (Play, Pause, Seek -10s, Seek +10s) in the system PiP window, and automatically suppresses unclickable Flutter UI overlays.

**Q: Does iOS use CocoaPods or Swift Package Manager?**  
A: Both. Flutter 3.44 and later uses Swift Package Manager by default and builds this plugin from its `Package.swift`. Turn Swift Package Manager off with `flutter config --no-enable-swift-package-manager` to build it from the podspec instead. You do not add the plugin manually in either case. Warnings that name `flutter_inappwebview_ios` or `media_kit_video` come from those dependencies, which are still CocoaPods-only.

---

## 🔮 Roadmap

- [x] Smart auto-detection of YouTube vs. direct streams
- [x] Double-tap-to-seek gesture (±10s) and `-10s` / `+10s` buttons
- [x] Hold-to-2x speed gesture (`2x ⏩`) on long-press
- [x] Speed list (`0.75x` - `2x`)
- [x] Timeline hover and scrub preview
- [x] Video Chapters (`VideoChapter`) with segmented progress bar markers
- [x] Netflix-style Episodes Drawer with thumbnail progress bars
- [x] Audio track and subtitle menus
- [x] Anti-Screen Capture Shield (`preventScreenCapture: true`)
- [x] Persistent Disk Caching for offline replay (`CachedVideoPlayerPlus`)
- [x] In-Memory Bytes Playback (`videoBytes`)
- [x] True OS-Level Picture-in-Picture & Fullscreen (Android `RemoteAction`s, Windows `HWND_TOPMOST`, Web HTML5)
- [x] YouTube Error 150/153 bypass via localhost origin
- [x] YouTube's own controls and picture-in-picture
- [x] Built-in Arabic (RTL) & English (LTR) localization (`PlayerTextConfig.arabic()`)
- [x] Custom HTTP headers for authenticated/tokenized video streams (not in browsers)
- [x] Automatic multi-bitrate track switcher directly from HLS manifests (`autoHlsQualities`)
- [x] Custom poster/thumbnail image before playback starts

### What the package does not do

- Casting: the companion package `adaptive_video_player_cast` finds Chromecast devices (Android and iOS) and opens the AirPlay sheet (iOS). Web, desktop and Linux do not cast. DRM: the screens and callbacks are there, but your own library protects. Nothing is decrypted by the package.
- Download of HLS or DASH streams, and any download in a browser.
- Request headers in a browser; use a signed link there.
- The watching features, ads, casting and download on YouTube videos.

Got a feature request? [Open an issue](https://github.com/ahmedalam782/adaptiveVideoPlayer/issues).

---

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

---

## 📝 License

Licensed under the MIT License — see the [LICENSE](LICENSE) file for details.

---

## 👨‍💻 Author

**Ahmed Mohamed Osman** · GitHub: [@ahmedalam782](https://github.com/ahmedalam782)

## 🙏 Dependencies

- [material_ui](https://pub.dev/packages/material_ui) — Material widgets
- [video_player](https://pub.dev/packages/video_player) — Flutter's official video player
- [video_player_platform_interface](https://pub.dev/packages/video_player_platform_interface) — Platform interface
- [video_player_media_kit](https://pub.dev/packages/video_player_media_kit) — Windows and Linux playback via media_kit
- [video_player_win](https://pub.dev/packages/video_player_win) — Windows fallback via Media Foundation
- [cached_video_player_plus](https://pub.dev/packages/cached_video_player_plus) — Disk caching
- [flutter_inappwebview](https://pub.dev/packages/flutter_inappwebview) — WebView for YouTube
- [url_launcher](https://pub.dev/packages/url_launcher) — Launching external URLs safely
- [web](https://pub.dev/packages/web) — Modern Web APIs for WASM compatibility
- [ffi](https://pub.dev/packages/ffi) — Windows window calls
