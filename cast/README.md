# adaptive_video_player_cast

Real TV casting for [`adaptive_video_player`](../README.md).

- **Chromecast** (Android and iOS): finds the TVs on the Wi-Fi, plays the video
  there from the same second, and follows pause, play, the ten second buttons
  and stop.
- **AirPlay** (iOS): adds an "AirPlay" row that opens the system AirPlay sheet.
  Apple does not give apps the list of AirPlay devices, only this sheet. When
  the viewer picks a TV, iOS sends the playing video there.
- Web, desktop and Linux: nothing is found, and the TV button says there are no
  devices.

The main package stays free of casting libraries. Only apps that cast add this
one.

## Use it

```yaml
dependencies:
  adaptive_video_player: ^2.1.0
  adaptive_video_player_cast:
    path: ../cast # or the version you publish
```

```dart
final cast = AdaptiveCastController();

@override
void initState() {
  super.initState();
  cast.init(); // once
}

@override
void dispose() {
  cast.dispose();
  super.dispose();
}

// ...
ListenableBuilder(
  listenable: cast,
  builder: (_, _) => AdaptiveVideoPlayer(
    config: VideoConfig(
      videoUrl: url,
      cast: cast.config(url, title: 'My video'), // isLive: true for a live
    ),
  ),
);
```

`AdaptiveCastController` takes `airPlay: false` to list Chromecast only,
`airPlayLabel` for the row's text, and `searchFor` for how long it looks after
the list opens (25 seconds).

## Setup in your app

### iOS (16 or later)

`Info.plist`:

```xml
<key>NSLocalNetworkUsageDescription</key>
<string>The app uses the local network to find TVs and Chromecast devices on your Wi-Fi.</string>
<key>NSBonjourServices</key>
<array>
  <string>_googlecast._tcp</string>
  <string>_CC1AD845._googlecast._tcp</string>
</array>
```

Use your own Cast application ID in the second line if you have one, and pass
it to `cast.init(appId: ...)`. iOS asks the viewer once for the Local Network
permission.

**Swift Package Manager:** `flutter_chrome_cast` 2.0.0 declares iOS 15 in its
own `Package.swift`, but the Cast SDK it uses needs iOS 16, so Xcode stops with
"The package product 'GoogleCast-product' requires minimum platform version
16.0". Until that is fixed in `flutter_chrome_cast`, make your app use
CocoaPods. Add this to your app's `pubspec.yaml` (it needs a Flutter version that
reads the setting; on older ones run `flutter config
--no-enable-swift-package-manager` instead), then run `flutter clean`:

```yaml
flutter:
  config:
    enable-swift-package-manager: false
```

Set the app's iOS deployment target to 16.0 as well (`platform :ios, '16.0'` in
the `Podfile` and `IPHONEOS_DEPLOYMENT_TARGET` in Xcode).

### Android

`android/app/build.gradle.kts`: compile against Android 37 or later. The
`permission_handler` plugin that the Cast library brings in needs it.

```kotlin
android {
    compileSdk = 37
}
```

`AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK"/>

<application ...>
  <meta-data
      android:name="com.google.android.gms.cast.framework.OPTIONS_PROVIDER_CLASS_NAME"
      android:value="com.felnanuke.google_cast.GoogleCastOptionsProvider" />
  <service
      android:name="com.google.android.gms.cast.framework.media.MediaNotificationService"
      android:exported="false"
      android:foregroundServiceType="mediaPlayback" />
</application>
```

## What can be cast

- The TV opens the link **by itself**. It must be a public `http` or `https`
  link. A link to `localhost`, a file on the phone, or one that needs the
  phone's cookies or headers cannot be cast.
- MP4, WebM, HLS (`.m3u8`) and DASH (`.mpd`). HLS and DASH on the TV need the
  server to allow cross-origin requests (CORS).
- YouTube videos are not cast this way.
- The phone and the TV must be on the same Wi-Fi. A guest or isolated network
  hides the TVs.

## Test it

```bash
flutter test
```

The tests use a fake backend, so they need no TV. To try the real thing you
need a Chromecast on the same Wi-Fi as an iPhone or Android phone. The iOS
simulator cannot show AirPlay devices.
