---
name: adaptive-video-player-usage
description: >-
  Adds, configures or upgrades the adaptive_video_player Flutter package in an
  app: YouTube and direct videos, live streams, subtitles, qualities, lessons
  and series, ads, offline download, reels, stories, audio. Use when the user
  wants video playback in a Flutter app or mentions adaptive_video_player.
---

# Using adaptive_video_player in an app

You are changing the user's app, not the package. Make the change yourself:
edit their files, run the commands, and check the result.

## Steps

1. Read the app's `pubspec.yaml`, `lib/main.dart` and the screen that should
   show video. Note the target platforms and the app's languages.
2. Add or upgrade the dependency (below), then run `flutter pub get`.
3. Do the setup for each platform the app has a folder for.
4. Add only what the user asked for. Every option is off until you send it, so
   do not add sample links, callbacks or buttons they did not ask for.
5. Run `flutter analyze`. Build for one platform they target.
6. Tell the user what you changed and what they still have to supply (links,
   tokens, a casting or DRM library).

If an API below does not match the installed version, trust the package source
in the pub cache over this file.

## Install

Needs Flutter 3.47 or later and Dart 3.13 or later.

Check the latest version at
`https://pub.dev/api/packages/adaptive_video_player`. If it is 2.1.0 or later:

```yaml
dependencies:
  adaptive_video_player: ^2.1.0
```

If pub.dev is still older, use the repository:

```yaml
dependencies:
  adaptive_video_player:
    git:
      url: https://github.com/ahmedalam782/adaptiveVideoPlayer.git
      ref: master
```

## Setup

### main.dart

Needed for Windows and Linux, harmless elsewhere:

```dart
import 'package:adaptive_video_player/adaptive_video_player.dart';
import 'package:flutter/widgets.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  AdaptiveVideoPlayerPlatform.ensureInitialized();
  runApp(const SizedBox());
}
```

Keep the app's own `runApp` argument.

### Apps with a non-English language

The player uses `material_ui`. Without its delegates an Arabic (or any other
non-English) app fails with `No MaterialLocalizations found`. Add
`material_ui: ^1.13.0` and put `...GlobalMaterialLocalizations.delegates`
(imported from `package:material_ui/material_ui.dart`) in the app's
`localizationsDelegates`, keeping the delegates already there.

### Android, `android/app/src/main/AndroidManifest.xml`

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.WAKE_LOCK"/>
<uses-permission android:name="android.permission.FOREGROUND_SERVICE"/>
```

On the main `<activity>`, for picture-in-picture and fullscreen:

```xml
android:supportsPictureInPicture="true"
android:configChanges="orientation|keyboardHidden|keyboard|screenSize|smallestScreenSize|locale|layoutDirection|fontScale|screenLayout|density|uiMode"
```

Add `android:usesCleartextTraffic="true"` to `<application>` only for `http://`
links.

### iOS, `ios/Runner/Info.plist` (iOS 13 or later)

```xml
<key>io.flutter.embedded_views_preview</key>
<true/>
<key>UIBackgroundModes</key>
<array>
  <string>audio</string>
</array>
```

Do not add the package to the Podfile or to Xcode's package list by hand.

### macOS

In both `DebugProfile.entitlements` and `Release.entitlements`:

```xml
<key>com.apple.security.network.client</key>
<true/>
```

### Windows, Linux, web

- Windows: YouTube needs NuGet to build (`winget install Microsoft.NuGet`).
- Linux: needs `libwebkit2gtk-4.1-dev`.
- Web: video hosts must allow CORS.

## The one widget

`AdaptiveVideoPlayer(config: VideoConfig(...))` picks YouTube or the direct
player (MP4, HLS, DASH, a file) from `videoUrl`. To switch videos, pass a new
`videoUrl` to the same widget.

```dart
AdaptiveVideoPlayer(
  config: VideoConfig(videoUrl: url),
)
```

A full-width 16:9 player in a page:

```dart
AspectRatio(
  aspectRatio: 16 / 9,
  child: AdaptiveVideoPlayer(
    config: VideoConfig(videoUrl: url, title: 'Lesson 1'),
  ),
)
```

## Recipes

Each block is an expression. `url` is a video link.

### Subtitles, qualities, chapters

An HLS link lists its own qualities; send `qualities` only for separate files.

```dart
VideoConfig(
  videoUrl: url,
  qualities: [
    VideoQuality(title: '1080p', url: url),
    VideoQuality(title: '480p', url: url, note: 'Saves data'),
  ],
  subtitles: [
    SubtitleTrack.fromNetwork(id: 'ar', title: 'العربية', url: subtitleUrl),
    SubtitleTrack.fromAsset(
      id: 'en',
      title: 'English',
      assetPath: 'assets/en.srt',
    ),
  ],
  chapters: const [
    VideoChapter(title: 'Intro', startTime: Duration.zero),
    VideoChapter(title: 'Lesson', startTime: Duration(seconds: 40)),
  ],
)
```

### Live stream

```dart
VideoConfig(
  videoUrl: url,
  isLive: true,
  viewerCount: '1.2K',
  // Only for signed links that expire.
  freshUrl: () async => url,
)
```

### Course or series

```dart
VideoConfig(
  videoUrl: url,
  title: 'Course name',
  episodes: episodes,
  currentEpisode: episodes.first,
  onEpisodeSelected: (episode) {
    // setState: play episode.videoUrl and mark it current.
  },
  onNextEpisode: () {
    // setState: move to the next one. Pass null on the last.
  },
  playerConfig: const YouTubePlayerConfig(
    playback: PlayerPlaybackConfig(
      nextEpisodeCountdown: Duration(seconds: 10),
    ),
  ),
)
```

`VideoEpisode(id: '1', number: 1, title: 'First', videoUrl: '...',
thumbnailUrl: '...', watchedProgress: 0.4)`.

### Resume, progress, skip intro, preview, watermark

Direct videos only, not YouTube.

```dart
VideoConfig(
  videoUrl: url,
  headers: const {'Authorization': 'Bearer TOKEN'}, // not sent on web
  startAt: savedPosition,
  askBeforeResume: true,
  onProgress: (position, total) {},
  onCompleted: () {},
  skipIntro: const SkipRange(Duration.zero, Duration(seconds: 30)),
  preview: FreePreview(until: const Duration(minutes: 2), onLocked: () {}),
  watermark: const VideoWatermark('user@example.com'),
)
```

### A question in the middle, your own button

```dart
VideoConfig(
  videoUrl: url,
  cues: [
    VideoCue(
      at: const Duration(seconds: 20),
      builder: (context, resume) => Center(
        child: GestureDetector(onTap: resume, child: const Text('Continue')),
      ),
    ),
  ],
  buttons: [
    PlayerButton(icon: Icons.share_rounded, label: 'Share', onTap: () {}),
  ],
)
```

### Ads and banners

```dart
VideoConfig(
  videoUrl: url,
  ads: [VideoAd(url: adUrl, skipAfter: const Duration(seconds: 5))],
  banners: [
    VideoBanner(
      at: const Duration(seconds: 10),
      duration: const Duration(seconds: 8),
      builder: (context) => const Text('Your banner'),
    ),
  ],
)
```

### Offline download

`savePath` returns the full file path; use the app's documents folder
(`path_provider`). Keep the `VideoDownload` in a `State` and dispose it. Not on
web, and not for HLS or DASH.

```dart
AdaptiveVideoPlayer(
  config: VideoConfig(videoUrl: url, download: download),
)
```

```dart
AdaptiveDownloadList(
  downloads: [VideoDownload(url: url, title: 'Lesson 1', savePath: savePath)],
  onPlay: (download) {
    // Play download.path with VideoConfig(videoUrl: path, isFile: true).
  },
)
```

### Casting and DRM are screens only

The package does not cast or decrypt. It draws the screens and calls you; the
user's own libraries do the work. Say so if they ask for either.

```dart
VideoConfig(
  videoUrl: url,
  cast: CastConfig(
    devices: const [CastDevice(id: 'tv', name: 'Living room')],
    onSelect: (device, position) {},
    onStop: () {},
  ),
  drm: DrmConfig(licenseUrl: url, check: (licenseUrl) async => true),
)
```

### Control from code

Keep one `AdaptivePlayerController` in a `State` and dispose it. It offers
`play`, `pause`, `seekTo`, `setSpeed`, `setVolume`, `toggleMute`, and
`isPlaying`, `position`, `duration`.

```dart
AdaptiveVideoPlayer(
  config: VideoConfig(videoUrl: url, controller: controller),
)
```

### Events, errors, protection

```dart
VideoConfig(
  videoUrl: url,
  onAnalyticsEvent: (event, data) {
    if (event == PlayerEvents.videoError) debugPrint('$data');
  },
  preventScreenCapture: true, // Android, iOS, Windows; best effort on web
  enableCache: true,
)
```

### Look, language, controls

Arabic apps get Arabic texts without passing any. Media controls stay left to
right in Arabic.

```dart
VideoConfig(
  videoUrl: url,
  playerConfig: const YouTubePlayerConfig(
    text: PlayerTextConfig.english(),
    style: PlayerStyleConfig(progressBarPlayedColor: Color(0xFFE53935)),
    visibility: PlayerVisibilityConfig(
      showSettingsButton: true,
      showBackButton: true,
      skipDuration: Duration(seconds: 15),
    ),
    playback: PlayerPlaybackConfig(autoPlay: true, mute: true),
  ),
)
```

Browsers block autoplay with sound, so use `mute: true` with `autoPlay` on web.

### Reels, stories, sound only, previews

```dart
AdaptiveReelsPlayer<String>(
  videos: links,
  video: (link) => ReelVideo(url: link),
)
```

```dart
AdaptiveStoriesPlayer<String>(
  stories: links,
  video: (link) => ReelVideo(url: link),
  onClose: () {},
)
```

```dart
AdaptiveAudioPlayer(
  config: VideoConfig(videoUrl: url, title: 'Episode 1'),
  subtitle: 'Podcast name',
)
```

```dart
AdaptiveVideoPreview(video: ReelVideo(url: url), onTap: () {})
```

```dart
AdaptiveVideoSlider<String>(
  videos: links,
  video: (link) => ReelVideo(url: link),
  title: 'Watch next',
)
```

## Upgrading from 2.0 to 2.1

Change the version, then check these:

- The default control bar is `BottomBarLayout.inline`. For the old pills set
  `PlayerStyleConfig(bottomBarLayout: BottomBarLayout.youtubePills)`.
- Media controls stay left to right in Arabic. For the old mirroring set
  `PlayerPlaybackConfig(mirrorProgressBarInRtl: true)`.
- An Arabic app now gets Arabic texts. Pass `PlayerTextConfig.english()` to keep
  English.
- `video_initialized` can send a `null` duration; handle it in analytics code.
- `ResponsiveSpeedSheet` and the speed stepper classes are deprecated.

Search the app for these, fix what applies, and run `flutter analyze`. The full
list is in the package's `CHANGELOG.md`.

## Limits to tell the user

- YouTube keeps YouTube's own controls. Ads, resume, watermark, cues, download
  and custom headers work with direct videos only.
- Screen capture blocking does nothing on macOS and Linux.
- No client-side block stops a camera pointed at the screen.
