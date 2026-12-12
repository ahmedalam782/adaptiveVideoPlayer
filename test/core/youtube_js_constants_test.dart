import 'package:flutter_test/flutter_test.dart';
import 'package:adaptive_video_player/adaptive_video_player.dart';

void main() {
  group('YouTubeJsHandler', () {
    test('handlerName and event constants are correctly defined', () {
      expect(YouTubeJsHandler.handlerName, 'YouTubePlayerHandler');
      expect(YouTubeJsHandler.onReady, 'onReady');
      expect(YouTubeJsHandler.onTimeUpdate, 'onTimeUpdate');
      expect(YouTubeJsHandler.onStateChange, 'onStateChange');
      expect(YouTubeJsHandler.onError, 'onError');
      expect(YouTubeJsHandler.onEnterFullscreen, 'onEnterFullscreen');
      expect(YouTubeJsHandler.onExitFullscreen, 'onExitFullscreen');
      expect(YouTubeJsHandler.onEscapeKey, 'onEscapeKey');
      expect(YouTubeJsHandler.onSeekForward, 'onSeekForward');
      expect(YouTubeJsHandler.onSeekBackward, 'onSeekBackward');
      expect(YouTubeJsHandler.onToggleFullscreen, 'onToggleFullscreen');
      expect(YouTubeJsHandler.onOpenPip, 'onOpenPip');
      expect(YouTubeJsHandler.onTouchActivity, 'onTouchActivity');
      expect(
        YouTubeJsHandler.onControlsVisibilityChanged,
        'onControlsVisibilityChanged',
      );
    });
  });

  group('YouTubeJsCommands', () {
    test('command constants are well-formed', () {
      expect(YouTubeJsCommands.playVideo, 'playVideo();');
      expect(YouTubeJsCommands.pauseVideo, 'pauseVideo();');
      expect(YouTubeJsCommands.muteVideo, 'muteVideo();');
      expect(YouTubeJsCommands.unMuteVideo, 'unMuteVideo();');
      expect(
        YouTubeJsCommands.exitFullscreen,
        contains('document.exitFullscreen()'),
      );
      expect(
        YouTubeJsCommands.getCurrentTime,
        contains('player.getCurrentTime()'),
      );
      expect(YouTubeJsCommands.isPlaying, contains('player.getPlayerState()'));
    });

    test('command factory methods interpolate arguments correctly', () {
      expect(YouTubeJsCommands.seekTo(45), 'seekTo(45);');
      expect(
        YouTubeJsCommands.setLanguage('ar', 'rtl'),
        "setLanguage('ar', 'rtl');",
      );
      final init = YouTubeJsCommands.initPlayer(
        videoId: 'abc123xyz',
        autoPlay: 1,
        mute: 0,
        startAt: 15,
        lang: 'en',
        dir: 'ltr',
      );
      expect(init, "initPlayer('abc123xyz', 1, 0, 15, 'en', 'ltr');");

      final initWithControls = YouTubeJsCommands.initPlayer(
        videoId: 'abc123xyz',
        autoPlay: 1,
        mute: 0,
        startAt: 15,
        lang: 'en',
        dir: 'ltr',
        controls: 0,
      );
      expect(
        initWithControls,
        "initPlayer('abc123xyz', 1, 0, 15, 'en', 'ltr', 0);",
      );
      expect(
        YouTubeJsCommands.setShowMiniPlayer(true),
        contains('setShowMiniPlayer(true)'),
      );
      expect(
        YouTubeJsCommands.setShowMiniPlayer(false),
        contains('setShowMiniPlayer(false)'),
      );
      expect(
        YouTubeJsCommands.setPipButtonCompact(true),
        contains('setPipButtonCompact(true)'),
      );
      expect(
        YouTubeJsCommands.setPipButtonCompact(false),
        contains('setPipButtonCompact(false)'),
      );
    });
  });

  group('YouTubeJsScripts', () {
    test(
      'finds iOS by navigator.platform, because the User-Agent is desktop',
      () {
        // The WebView sends a Windows Chrome User-Agent, so on an iPhone the
        // script must not rely on the User-Agent, or it would keep turning
        // Picture-in-Picture off right after the viewer starts it.
        expect(YouTubeJsScripts.desktopUserAgent, isNot(contains('iPhone')));
        expect(
          YouTubeJsScripts.injectedPlayerScript,
          contains(r'/iPad|iPhone|iPod/.test(navigator.platform'),
        );
      },
    );

    test('scripts and permissions constants are non-empty and well-formed', () {
      expect(YouTubeJsScripts.desktopUserAgent, contains('Chrome'));
      expect(YouTubeJsScripts.iframeAllowPermissions, contains('fullscreen'));
      expect(
        YouTubeJsScripts.injectedPlayerScript,
        contains('function keepVideoPipState()'),
      );
      // The embed keeps YouTube's own design.
      expect(
        YouTubeJsScripts.injectedPlayerScript,
        isNot(contains("createElement('style')")),
      );
      expect(YouTubeJsScripts.injectedPlayerScript, isNot(contains('autonav')));
      expect(YouTubeJsScripts.injectedPlayerScript, contains('sendToFlutter'));
      expect(
        YouTubeJsScripts.injectedPlayerScript,
        contains('isEmbedPlayerDocument'),
      );
      expect(
        YouTubeJsScripts.injectedPlayerScript,
        contains('adaptive-pip-anchor'),
      );
    });
  });
}
