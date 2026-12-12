import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../core/constants/player_events.dart';
import '../../core/utils/player_rules.dart';
import '../models/video_config.dart';
import '../normal_video_player.dart';
import '../utils/cached_player_export.dart';
import '../utils/file_utils_export.dart';
import '../utils/playback_error_utils.dart';
import '../utils/video_format_hint.dart';
import '../utils/initialized_registry.dart';
import '../utils/network_controller.dart';
import '../utils/video_player_web_safe.dart';
import '../../core/services/adaptive_video_preloader.dart';
import 'normal_player_live_reconnect_mixin.dart';

/// Mixin handling VideoPlayerController initialization, URL validation, and seamless quality changes
/// for [NormalVideoPlayer].
mixin NormalPlayerControllerMixin
    on State<NormalVideoPlayer>, NormalPlayerLiveReconnectMixin {
  VideoPlayerController? videoPlayerController;
  bool isInitialized = false;
  bool hasError = false;
  String errorMessage = '';
  bool get hasInMemoryData => widget.videoBytes != null;
  bool get useFileController => widget.isFile && !hasInMemoryData;
  late String effectiveSource;
  VideoQuality? currentQuality;

  /// A question is on screen, so a loaded video must wait.
  bool get holdsPlayback;

  Map<String, String> get _headers => widget.config.headers ?? const {};

  /// Where the video was when it broke, so Retry continues from there.
  Duration? positionAtError;
  Duration _lastPosition = Duration.zero;
  bool _lastPlaying = false;

  /// "Next" after a video ended: the one that opens plays.
  bool playNextOpened = false;
  Duration? _recoveredAt;
  bool _wasLive = false;
  double _lastVolume = 1;
  double _lastSpeed = 1;
  VoidCallback? _listener;

  /// Counts loads, so one that was overtaken by a newer one is thrown away.
  int _load = 0;

  /// The web reports a negative length for a stream with no end.
  bool get effectiveIsLive =>
      isLiveSource(widget.isLive, currentQuality) ||
      (videoPlayerController?.value.duration.isNegative ?? false);

  void initControllerState() {
    currentQuality = widget.initialQuality ?? widget.qualities?.firstOrNull;
    updateEffectiveSource();
    _didAttemptDecodeRecovery = false;
  }

  void syncQualityOnUpdate(NormalVideoPlayer oldWidget) {
    // Qualities read from the HLS playlist arrive after the video started:
    // "Auto" is the playlist already playing, so mark it without reloading.
    final arrived = widget.qualities;
    if (currentQuality == null &&
        (oldWidget.qualities?.isEmpty ?? true) &&
        arrived != null &&
        arrived.isNotEmpty &&
        arrived.first.url == widget.videoSource) {
      currentQuality = arrived.first;
      return;
    }
    if (widget.qualities != null &&
        widget.qualities!.isNotEmpty &&
        currentQuality != null) {
      final oldList = oldWidget.qualities;
      final oldIndex = oldList != null ? oldList.indexOf(currentQuality!) : -1;
      if (oldIndex >= 0 && oldIndex < widget.qualities!.length) {
        currentQuality = widget.qualities![oldIndex];
      } else {
        final byUrl = widget.qualities!
            .where(
              (q) =>
                  q.url == currentQuality!.url &&
                  q.isLive == currentQuality!.isLive,
            )
            .firstOrNull;
        if (byUrl != null) {
          currentQuality = byUrl;
        }
      }
    }
  }

  void updateEffectiveSource() {
    if (hasInMemoryData) {
      effectiveSource =
          'data:video/mp4;base64,${base64Encode(widget.videoBytes!)}';
    } else if (currentQuality != null) {
      effectiveSource = currentQuality!.url;
    } else {
      effectiveSource = widget.videoSource;
    }
  }

  bool isValidVideoUrl(String url) {
    if (url.isEmpty) return false;
    if (url.startsWith('data:')) return true;

    if (useFileController) {
      return checkFileExists(url);
    }

    if (widget.extension != null) return true;

    try {
      final uri = Uri.parse(url);
      if (!uri.hasScheme || (uri.scheme != 'http' && uri.scheme != 'https')) {
        return false;
      }
      final path = uri.path.toLowerCase();
      if (path.contains('.')) {
        return VideoFileExtension.isSupported(path);
      }
      return true;
    } catch (e) {
      log('URL validation error: $e');
      return false;
    }
  }

  /// The Windows and Linux backend never reports a link it cannot open, it just
  /// keeps loading. Give up after a while so the viewer gets Retry.
  Future<T> _orGiveUp<T>(Future<T> loading) {
    // A stream opened without a connection may never answer at all.
    if (reconnecting) return loading.timeout(const Duration(seconds: 10));
    final silent =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.windows ||
            defaultTargetPlatform == TargetPlatform.linux);
    return silent ? loading.timeout(const Duration(seconds: 30)) : loading;
  }

  /// The quality to open a new video with: the one with the same name as the
  /// viewer's, so a picked resolution carries on.
  VideoQuality? qualityForNewVideo() {
    final list = widget.qualities;
    if (list == null || list.isEmpty) return null;
    return list.where((q) => q.title == currentQuality?.title).firstOrNull ??
        widget.initialQuality ??
        list.first;
  }

  /// Swaps in a different video: from the beginning, and playing if the last
  /// one was. The old picture stays until the new one is ready, so fullscreen
  /// is kept.
  Future<void> openVideo(
    String url, {
    required VideoQuality? quality,
    Duration? startAt,
    required VoidCallback onPlaybackUpdate,
    required void Function(bool) onEnsurePlayback,
  }) {
    cancelReconnect();
    final old = videoPlayerController;
    // The error widget and a video that never loaded have nothing to carry on.
    final wasPlaying =
        playNextOpened || (old?.value.isPlaying ?? false) || _lastPlaying;
    playNextOpened = false;
    try {
      old?.removeListener(onPlaybackUpdate);
      old?.pause();
    } catch (_) {}
    setState(() {
      currentQuality = quality;
      effectiveSource = url;
      if (hasError) isInitialized = false;
      hasError = false;
    });
    positionAtError = null;
    _lastPosition = Duration.zero;
    _lastPlaying = wasPlaying;
    _recoveredAt = null;
    _isRecoveringDecode = false;
    _didAttemptDecodeRecovery = false;
    return initializeVideo(
      startAt: startAt,
      wasPlaying: wasPlaying,
      onPlaybackUpdate: onPlaybackUpdate,
      onEnsurePlayback: onEnsurePlayback,
    );
  }

  Future<void> changeQuality(
    VideoQuality newQuality, {
    required VoidCallback onPlaybackUpdate,
    required void Function(bool) onEnsurePlayback,
  }) async {
    if (currentQuality == newQuality || !mounted) return;
    cancelReconnect();
    final previousQuality = currentQuality;

    setState(() {
      currentQuality = newQuality;
    });

    if (newQuality.url == effectiveSource) {
      return;
    }

    final currentPosition =
        videoPlayerController?.value.position ?? Duration.zero;
    final isPlaying = videoPlayerController?.value.isPlaying ?? false;
    final currentVolume = videoPlayerController?.value.volume ?? 1.0;
    final currentSpeed = videoPlayerController?.value.playbackSpeed ?? 1.0;
    final oldController = videoPlayerController;
    _didAttemptDecodeRecovery = false;
    final load = ++_load;

    // Held until the player takes it over, so a failure can release it.
    VideoPlayerController? pending;
    try {
      final formatHint = videoFormatHint(newQuality.url, widget.extension);

      VideoPlayerController? cachedController;
      if (widget.config.enableCache &&
          !isLiveSource(widget.isLive, newQuality) &&
          formatHint == null) {
        cachedController = await _orGiveUp(
          createCachedVideoController(
            Uri.parse(newQuality.url),
            httpHeaders: _headers,
            videoPlayerOptions: VideoPlayerOptions(
              allowBackgroundPlayback: true,
              mixWithOthers: true,
            ),
          ),
        );
      }

      final VideoPlayerController newController;
      if (useFileController) {
        newController = pending = getFileVideoController(newQuality.url);
        await _orGiveUp(newController.initialize());
      } else if (cachedController != null) {
        newController = pending = cachedController;
      } else {
        newController = _networkController(newQuality, formatHint);
        pending = newController;
        await _orGiveUp(newController.initialize());
      }
      if (!mounted || load != _load) {
        await newController.dispose();
        return;
      }
      // The same video at another resolution, not a new one to report.
      initializedReported[newController] = true;
      newController.addListener(onPlaybackUpdate);
      if (!isLiveSource(widget.isLive, newQuality) &&
          currentPosition > Duration.zero) {
        final maxDur = newController.value.duration;
        final target = (maxDur > Duration.zero && currentPosition > maxDur)
            ? maxDur
            : currentPosition;
        await newController.seekTo(target);
      }
      await newController.setVolume(currentVolume);
      if (currentSpeed != 1.0) {
        await newController.setPlaybackSpeed(currentSpeed);
      }
      if (widget.playback.loop) {
        await newController.setLooping(true);
      }
      if (isPlaying) {
        await newController.play();
      }

      // The page was left while the new quality was being prepared.
      if (!mounted || load != _load) {
        await newController.dispose();
        return;
      }
      setState(() {
        videoPlayerController = newController;
        currentQuality = newQuality;
        effectiveSource = newQuality.url;
      });
      pending = null;

      try {
        oldController?.removeListener(onPlaybackUpdate);
      } catch (_) {}
      if (oldController != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          try {
            oldController.dispose();
          } catch (_) {}
        });
      }
    } catch (e) {
      log('Error during seamless quality change: $e');
      _reportError('quality change', e);
      unawaited(pending?.dispose());
      if (!mounted || load != _load) return;
      currentQuality = newQuality;
      updateEffectiveSource();
      await oldController?.dispose();
      await initializeVideo(
        startAt: currentPosition,
        wasPlaying: isPlaying,
        onPlaybackUpdate: onPlaybackUpdate,
        onEnsurePlayback: onEnsurePlayback,
      );
      // The chosen rendition would not open (an address that expired, or one
      // the server refuses on its own). Go back to the one that was playing
      // instead of leaving the viewer on an error.
      if (mounted && hasError && previousQuality != null) {
        setState(() {
          hasError = false;
          currentQuality = previousQuality;
        });
        updateEffectiveSource();
        await initializeVideo(
          startAt: currentPosition,
          wasPlaying: isPlaying,
          onPlaybackUpdate: onPlaybackUpdate,
          onEnsurePlayback: onEnsurePlayback,
        );
      }
    }
  }

  VideoPlayerController _networkController(
    VideoQuality? quality,
    VideoFormat? formatHint,
  ) => networkController(
    Uri.parse(quality?.url ?? effectiveSource),
    headers: _headers,
    formatHint: formatHint,
    options: VideoPlayerOptions(
      allowBackgroundPlayback: true,
      mixWithOthers: true,
    ),
    onEnded: isLiveSource(widget.isLive, quality) ? _liveEnded : null,
  );

  void _liveEnded(VideoPlayerController controller) {
    if (isInitialized && identical(controller, videoPlayerController)) {
      reconnectLive(play: true);
    }
  }

  @override
  Future<void> reopenLive() => initializeVideo(
    wasPlaying: playAfterReconnect,
    onPlaybackUpdate: _listener!,
    onEnsurePlayback: (_) {},
  );

  @override
  void giveUpLive() {
    if (!mounted) return;
    setState(() {
      hasError = true;
      errorMessage = widget.messages.videoLoadFailedText;
      positionAtError = _lastPosition;
    });
  }

  Future<void> initializeVideo({
    Duration? startAt,
    bool wasPlaying = false,
    required VoidCallback onPlaybackUpdate,
    required void Function(bool) onEnsurePlayback,
  }) async {
    VideoPlayerController? pending;
    final load = ++_load;
    _listener = onPlaybackUpdate;
    try {
      // An address that expires is asked for again each time the video opens,
      // unless the viewer picked one of the listed qualities.
      final fresh = widget.config.freshUrl;
      if (fresh != null &&
          (currentQuality == null ||
              currentQuality!.url == widget.videoSource)) {
        try {
          final url = await fresh();
          if (url.isNotEmpty && mounted && load == _load) {
            effectiveSource = url;
          }
        } catch (e) {
          log('Could not get a fresh address: $e');
        }
      }
      if (!isValidVideoUrl(effectiveSource)) {
        if (mounted) {
          setState(() {
            hasError = true;
            errorMessage = widget.messages.videoLoadFailedText;
          });
        } else {
          hasError = true;
          errorMessage = widget.messages.videoLoadFailedText;
        }
        return;
      }

      final bool isNetworkSource = !useFileController;
      if (isNetworkSource &&
          !effectiveSource.startsWith('data:') &&
          effectiveSource.startsWith('http://')) {
        log(
          'Warning: Using HTTP URL for video. Consider using HTTPS for production.',
        );
      }

      log(
        hasInMemoryData
            ? 'Playing in-memory video source'
            : 'Playing video from: $effectiveSource',
      );

      final formatHint = videoFormatHint(effectiveSource, widget.extension);

      final VideoPlayerController nextController;
      // The controller handed in by the app belongs to the first video only.
      final preloaded =
          (videoPlayerController == null
              ? widget.config.preloadedController
              : null) ??
          AdaptiveVideoPreloader.take(effectiveSource);

      if (preloaded != null && preloaded.value.isInitialized) {
        nextController = preloaded;
      } else if (useFileController) {
        final fileCtrl = getFileVideoController(effectiveSource);
        pending = fileCtrl;
        await _orGiveUp(fileCtrl.initialize());
        nextController = fileCtrl;
      } else {
        VideoPlayerController? cachedCtrl;
        if (widget.config.enableCache &&
            !effectiveIsLive &&
            formatHint == null) {
          cachedCtrl = await _orGiveUp(
            createCachedVideoController(
              Uri.parse(effectiveSource),
              httpHeaders: _headers,
              videoPlayerOptions: VideoPlayerOptions(
                allowBackgroundPlayback: true,
                mixWithOthers: true,
              ),
            ),
          );
        }
        if (cachedCtrl != null) {
          nextController = cachedCtrl;
        } else {
          final netCtrl = _networkController(currentQuality, formatHint);
          pending = netCtrl;
          await _orGiveUp(netCtrl.initialize());
          nextController = netCtrl;
        }
      }

      // The page was left while the video was loading. Without this it would
      // start playing with nothing on screen.
      if (!mounted || load != _load) {
        await nextController.dispose();
        return;
      }
      pending = null;

      final oldController = videoPlayerController;
      if (oldController != null) {
        // A reload of the same video is not a new one to report.
        if (initializedReported[oldController] == true &&
            oldController.dataSource == nextController.dataSource) {
          initializedReported[nextController] = true;
        }
        try {
          oldController.removeListener(onPlaybackUpdate);
        } catch (_) {}
      }
      videoPlayerController = nextController;
      videoPlayerController!.addListener(onPlaybackUpdate);

      if (startAt != null && !effectiveIsLive) {
        final maxDur = videoPlayerController!.value.duration;
        final target = (maxDur > Duration.zero && startAt > maxDur)
            ? maxDur
            : startAt;
        await videoPlayerController!.seekTo(target);
      }

      if (widget.playback.loop) {
        await videoPlayerController!.setLooping(true);
      }

      if (widget.playback.isMuted) {
        await videoPlayerController!.setVolume(0.0);
      }

      final speed = widget.playback.playbackSpeed;
      if (speed != null && speed > 0) {
        await videoPlayerController!.setPlaybackSpeed(speed);
      }

      // The volume and speed the viewer chose carry over.
      final last = oldController?.value;
      if (last != null && last.isInitialized && !last.hasError) {
        await videoPlayerController!.setVolume(last.volume);
        if (last.playbackSpeed != 1.0) {
          await videoPlayerController!.setPlaybackSpeed(last.playbackSpeed);
        }
      }
      // A dropped stream no longer knows them, so use what was last seen.
      final back = reconnecting;
      if (back) {
        await videoPlayerController!.setVolume(_lastVolume);
        if (_lastSpeed != 1.0) {
          await videoPlayerController!.setPlaybackSpeed(_lastSpeed);
        }
      }

      if (mounted) {
        setState(() {
          if (back) liveReconnected();
          isInitialized = true;
          hasError = false;
          positionAtError = null;
          _isRecoveringDecode = false;
        });
      }

      if (oldController != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          try {
            oldController.dispose();
          } catch (_) {}
        });
      }

      // After a reconnect the viewer's own pause wins over auto play.
      final start = back
          ? playAfterReconnect
          : wasPlaying || widget.playback.autoPlay;
      if (start && !holdsPlayback) {
        try {
          await videoPlayerController!.play();
        } catch (playError) {
          log(
            'Unmuted autoplay blocked by browser, falling back to muted autoplay: $playError',
          );
          try {
            await videoPlayerController!.setVolume(0.0);
            await videoPlayerController!.play();
          } catch (_) {}
        }
        onEnsurePlayback(true);
      }
    } catch (e) {
      unawaited(pending?.dispose());
      if (load != _load) return;
      if (reconnecting) {
        log('Reconnecting failed: $e');
        if (mounted) retryLive();
        return;
      }
      if (isBenignPlaybackError(e.toString())) {
        log('Ignoring benign playback interruption during initialization: $e');
        return;
      }
      log('Video player initialization error: $e');
      _reportError('initialize', e);
      if (mounted) {
        setState(() {
          hasError = true;
          if (e is PlatformException) {
            final errorMsg = e.message ?? e.toString();
            // A missing file is a loading problem, not a format one.
            if (isNetworkPlaybackError(errorMsg)) {
              errorMessage = widget.messages.videoLoadFailedText;
            } else if (errorMsg.contains('MediaCodec') ||
                errorMsg.contains('ExoPlaybackException') ||
                errorMsg.contains('MEDIA_ERR_SRC_NOT_SUPPORTED') ||
                errorMsg.contains('DEMUXER_ERROR') ||
                errorMsg.contains('PIPELINE_ERROR') ||
                errorMsg.contains('DECODE') ||
                errorMsg.contains('decode error') ||
                errorMsg.contains('not supported')) {
              errorMessage = widget.messages.videoNotCompatibleText;
            } else if (errorMsg.contains('security') ||
                errorMsg.contains('SecurityPolicy') ||
                errorMsg.contains('ERR_BLOCKED')) {
              errorMessage =
                  widget.messages.videoCannotBeLoadedSecurityPolicyText;
            } else {
              errorMessage = widget.messages.videoLoadFailedText;
            }
          } else {
            errorMessage = widget.messages.videoLoadFailedText;
          }
        });
      }
    }
  }

  void _reportError(String where, Object detail) {
    widget.onAnalyticsEvent?.call(PlayerEvents.videoError, {
      'where': where,
      'message': detail.toString(),
      'url': effectiveSource,
    });
  }

  bool _isRecoveringDecode = false;
  bool _didAttemptDecodeRecovery = false;

  void handleControllerPlaybackUpdate(
    VoidCallback onPipUpdate, {
    required VoidCallback listener,
  }) {
    if (!mounted || videoPlayerController == null) return;
    // The dropped controller keeps talking while the new one loads.
    if (reconnecting) return;
    final value = videoPlayerController!.value;
    if (!value.hasError && value.isInitialized) {
      _lastPosition = value.position;
      _lastPlaying = value.isPlaying;
      _lastVolume = value.volume;
      _lastSpeed = value.playbackSpeed;
      _wasLive = effectiveIsLive;
      if (_wasLive) {
        watchForStall(buffering: value.isBuffering && value.isPlaying);
      }
      // It has played on since the last reload, so another one is allowed.
      if (_recoveredAt != null &&
          value.position - _recoveredAt! > const Duration(seconds: 5)) {
        _recoveredAt = null;
        _didAttemptDecodeRecovery = false;
      }
    }
    if (value.hasError && !hasError) {
      final errorMsg = videoPlayerController!.value.errorDescription ?? '';
      if (isBenignPlaybackError(errorMsg)) {
        log('Ignoring benign playback interruption: $errorMsg');
        return;
      }
      log('Controller reported playback error: $errorMsg');
      _reportError('playback', errorMsg);

      // A live stream that was playing is opened again, as often as it takes.
      if (_wasLive && isInitialized) {
        reconnectLive(play: _lastPlaying);
        return;
      }

      // Reload once where it stopped after a dropped connection or a decoder
      // hiccup. The error value no longer holds the position, so use the last one.
      final isNetworkError = isNetworkPlaybackError(errorMsg);
      if ((isNetworkError ||
              errorMsg.contains('PIPELINE_ERROR') ||
              errorMsg.contains('decode error') ||
              errorMsg.contains('MEDIA_ERR_DECODE')) &&
          !_isRecoveringDecode &&
          !_didAttemptDecodeRecovery) {
        _isRecoveringDecode = true;
        _didAttemptDecodeRecovery = true;
        log('Reloading the video after a playback error...');
        final resumeAt = _lastPosition;
        final resumePlaying = _lastPlaying;
        _recoveredAt = resumeAt;
        positionAtError = resumeAt;
        initializeVideo(
          startAt: resumeAt,
          wasPlaying: resumePlaying,
          onPlaybackUpdate: listener,
          onEnsurePlayback: (_) {},
        ).whenComplete(() {
          _isRecoveringDecode = false;
          if (!resumePlaying && widget.playback.autoPlay && mounted) {
            videoPlayerController?.pause();
          }
        });
        return;
      }

      // The error from the failed controller keeps coming while it reloads.
      if (_isRecoveringDecode) return;
      positionAtError = _lastPosition;
      setState(() {
        hasError = true;
        if (isNetworkError) {
          errorMessage = widget.messages.videoLoadFailedText;
        } else if (errorMsg.contains('MediaCodec') ||
            errorMsg.contains('ExoPlaybackException') ||
            errorMsg.contains('MEDIA_ERR_SRC_NOT_SUPPORTED') ||
            errorMsg.contains('DEMUXER_ERROR') ||
            errorMsg.contains('PIPELINE_ERROR') ||
            errorMsg.contains('DECODE') ||
            errorMsg.contains('decode error') ||
            errorMsg.contains('not supported')) {
          errorMessage = widget.messages.videoNotCompatibleText;
        } else {
          errorMessage = errorMsg.isNotEmpty
              ? errorMsg
              : widget.messages.videoLoadFailedText;
        }
      });
    }
    onPipUpdate();
  }
}
