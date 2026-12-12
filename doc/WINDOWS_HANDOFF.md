# Windows, Android and web: what to check for 2.1.0

> على الويندوز اعمل `git pull`، افتح شات جديد في فولدر المشروع، واكتب:
> **"اقرأ `doc/WINDOWS_HANDOFF.md` ونفّذه"**.

The iOS and macOS work changed shared code. Windows, Android and web have not
been run since; only the automated checks and the Android and web builds have.

## Before running

```bash
flutter clean
flutter pub get
cd cast && flutter pub get
cd ../example && flutter pub get
```

- The example now compiles against Android SDK 37 (`permission_handler`, which
  the cast package brings in). Install that SDK if it is missing.
- Reply in Egyptian Arabic. Test muted, and close everything afterwards.
- No AI co-author or "Generated with" lines in commits. Check that
  `git config user.email` is your GitHub address before committing: a
  placeholder address gives the commit to someone else's account.

## Try by hand

| Case | Where | What to look for |
|------|-------|------------------|
| Live stream page | all three | LIVE tag; a seek bar only where the player reports the stream's length |
| Live: pause, play, GO LIVE | all three | comes back to the newest moment |
| Live: tap the picture | Android | shows and hides the controls, keeps playing |
| Centre play/pause button | Android | a tap on it pauses and plays |
| Small and narrow players | all three | no overflow stripes in the control bar |
| YouTube | all three | the mini player button appears only after the video starts, and hides in fullscreen |
| Quality list on an HLS link | all three | picking a quality keeps the sound |
| Ads, TV and offline page | Android | a real Chromecast on the same Wi-Fi, if there is one |

Then run the automated checks, including `flutter test` inside `example`.

## Known before publishing

- `example/test/sweep_test.dart` fails on a Mac at six window sizes ("A
  GlobalKey was used multiple times"). It fails the same way on the commit
  before this work (`65eba7a`). See whether it passes on Windows.
- `example/pubspec.yaml` depends on `../cast`, and `.pubignore` leaves `cast/`
  out of the published package, so the published example would not resolve.
  Decide before `flutter pub publish`: publish the cast package first and depend
  on it by version, or take casting out of the example.
- Do not publish to pub.dev unless asked.
