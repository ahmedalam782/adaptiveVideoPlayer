import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../feed/feed_clip.dart';
import '../../feed/feed_models.dart';
import '../models/video_config.dart';
import '../utils/video_player_web_safe.dart';

/// What one viewing of a video is doing, apart from how it is drawn: asking to
/// resume, showing a cue or an ad, locked, on a TV, or finished.
///
/// It listens to the video itself, so the rules hold inline, in fullscreen and
/// in the mini player.
class WatchSession extends ChangeNotifier {
  WatchSession(this.config) {
    _castState = _readCast();
    _listenDownload();
    reset(startAt: config.startAt);
  }

  VideoConfig config;

  /// Set by the player: a live stream has no position to resume or report.
  bool isLive = false;

  VideoPlayerController? _controller;
  VideoPlayerController? _replaced;

  /// Where the viewer stopped, while they have not answered yet.
  Duration? resumeAt;
  VideoCue? cue;
  bool locked = false;
  bool ended = false;

  /// The viewer tapped the end screen away to use the controls.
  bool endDismissed = false;
  bool introVisible = false;

  /// False until the video first plays, so the poster stays up.
  bool started = false;

  /// The ad on screen, and its video.
  VideoAd? ad;
  FeedClip? adClip;
  VideoPlayerController? _adVideo;
  Timer? _adTimeout;

  VideoBanner? banner;

  bool drmChecking = false;
  bool drmDenied = false;
  int _drmRun = 0;

  bool castPickerOpen = false;
  (String?, bool, String) _castState = (null, true, '');

  VideoDownload? _download;
  bool _disposed = false;

  final Set<(Duration, String)> _playedAds = {};
  final Set<Duration> _closedBanners = {};
  final Set<Duration> _shownCues = {};
  Duration _last = Duration.zero;
  int _reportedSecond = -1;
  bool _completed = false;

  /// The video is on a TV.
  bool get casting => config.cast?.playingOn != null;

  /// The video must not play here: something else has the screen.
  bool get holding =>
      resumeAt != null ||
      cue != null ||
      locked ||
      ad != null ||
      drmChecking ||
      drmDenied ||
      casting ||
      _prerollDue;

  bool get _autoPlay => config.playback.autoPlay;

  /// So a video that starts by itself does not flash before its first ad.
  bool get _prerollDue =>
      _autoPlay &&
      (config.ads?.any(
            (a) => a.at == Duration.zero && !_playedAds.contains((a.at, a.url)),
          ) ??
          false);

  /// Starts over for a different video. It does not notify, because it is
  /// called while the player is already rebuilding.
  void reset({Duration? startAt}) {
    _controller?.removeListener(_update);
    _replaced = _controller;
    _controller = null;
    resumeAt =
        config.askBeforeResume && (startAt ?? Duration.zero) > Duration.zero
        ? startAt
        : null;
    cue = null;
    locked = false;
    ended = false;
    endDismissed = false;
    introVisible = false;
    started = false;
    _shownCues.clear();
    _last = Duration.zero;
    _reportedSecond = -1;
    _completed = false;
    _closeAd();
    _playedAds.clear();
    _closedBanners.clear();
    banner = null;
    castPickerOpen = false;
    _checkDrm();
  }

  void _checkDrm() {
    final drm = config.drm;
    final run = ++_drmRun;
    drmDenied = false;
    drmChecking = drm != null;
    if (drm == null) return;
    Future<bool>.sync(() => drm.check(drm.licenseUrl))
        .catchError((Object _) => false)
        .then((allowed) {
          if (_disposed || run != _drmRun) return;
          drmChecking = false;
          drmDenied = !allowed;
          notifyListeners();
          if (allowed) _continue(play: _autoPlay);
        });
  }

  /// After a screen of ours leaves: whatever is next, or the video.
  void _continue({bool play = true}) {
    if (play && !casting) _controller?.play();
    _update();
  }

  void watch(VideoPlayerController controller) {
    if (identical(controller, _controller) ||
        identical(controller, _replaced)) {
      return;
    }
    _controller?.removeListener(_update);
    _controller = controller;
    controller.addListener(_update);
    // A paused video may stay silent, so its state is read once now. Later,
    // because this is called while the player builds.
    scheduleMicrotask(_update);
  }

  (String?, bool, String) _readCast() {
    final cast = config.cast;
    return (
      cast?.playingOn?.id,
      cast?.isPlaying ?? true,
      cast?.devices.map((d) => '${d.id} ${d.name}').join('|') ?? '',
    );
  }

  void _listenDownload() {
    if (identical(config.download, _download)) return;
    _download?.removeListener(notifyListeners);
    _download = config.download?..addListener(notifyListeners);
  }

  /// Call after [config] changes, so a bought video unlocks and the TV screen
  /// follows the TV.
  void configChanged() {
    _listenDownload();
    final cast = _readCast();
    if (cast != _castState) {
      final left = _castState.$1 != null && cast.$1 == null;
      _castState = cast;
      if (cast.$1 != null) _controller?.pause();
      notifyListeners();
      if (left) _continue();
    }
    final until = config.preview?.until;
    if (locked && (until == null || until > _last)) {
      locked = false;
      notifyListeners();
      _controller?.play();
    }
  }

  void _update() {
    final controller = _controller;
    if (controller == null) return;
    final value = controller.value;
    if (!value.isInitialized) return;

    final before = _screen;
    final position = value.position;
    final duration = value.duration;
    final seekable = !isLive && duration > Duration.zero;

    // A saved position at or past the end has nothing left to resume.
    final saved = resumeAt;
    if (saved != null &&
        duration > Duration.zero &&
        saved >= duration - const Duration(seconds: 2)) {
      resumeAt = null;
    }

    if (seekable) {
      _checkPreview(controller, position);
      _checkCues(position);
    }
    _checkAds(value, seekable);
    banner = _bannerAt(position);
    if (value.isPlaying || position > Duration.zero) started = true;
    introVisible = seekable && (config.skipIntro?.contains(position) ?? false);
    _last = position;

    if (holding) {
      if (value.isPlaying) controller.pause();
    } else if (seekable) {
      _report(position, duration);
    }
    ended = seekable && !locked && position >= duration && !value.isPlaying;
    if (!ended) endDismissed = false;

    if (before != _screen) notifyListeners();
  }

  Object get _screen =>
      (resumeAt, cue, locked, ended, introVisible, started, ad, banner);

  /// An ad starts when the video runs past its time, or before one that starts
  /// by itself.
  void _checkAds(VideoPlayerValue value, bool seekable) {
    final ads = config.ads;
    if (ads == null || ad != null) return;
    if (resumeAt != null || cue != null || locked) return;
    if (drmChecking || drmDenied || casting) return;
    final starting = _autoPlay && value.position == Duration.zero;
    if (!value.isPlaying && !starting) return;

    VideoAd? due;
    for (final next in ads) {
      if (next.at > Duration.zero && !seekable) continue;
      if (next.at > value.position) continue;
      if (_playedAds.contains((next.at, next.url))) continue;
      if (due == null || next.at > due.at) due = next;
    }
    if (due == null) return;
    // The earlier ones were jumped over; the viewer sees one, not a queue.
    for (final next in ads) {
      if (next.at <= value.position) _playedAds.add((next.at, next.url));
    }
    _startAd(due);
  }

  void _startAd(VideoAd next) {
    ad = next;
    final clip = FeedClip(ReelVideo(url: next.url), loop: false);
    adClip = clip;
    clip.addListener(_watchAd);
    clip.run(true, muted: _controller?.value.volume == 0);
    // An ad that does not load must not keep the viewer waiting.
    _adTimeout = Timer(const Duration(seconds: 8), finishAd);
  }

  void _watchAd() {
    final clip = adClip;
    if (clip == null) return;
    if (clip.failed) return finishAd();
    final video = clip.controller;
    if (video == null || identical(video, _adVideo)) return;
    _adTimeout?.cancel();
    _adVideo = video..addListener(_adMoved);
    notifyListeners();
  }

  void _adMoved() {
    final value = _adVideo?.value;
    if (value == null) return;
    if (value.hasError ||
        (value.duration > Duration.zero && value.position >= value.duration)) {
      finishAd();
    }
  }

  void _closeAd() {
    final clip = adClip;
    _adTimeout?.cancel();
    _adVideo?.removeListener(_adMoved);
    _adVideo = null;
    adClip = null;
    ad = null;
    if (clip == null) return;
    clip.removeListener(_watchAd);
    clip.run(false, muted: true);
    // The picture is still on screen until the next frame.
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => clip.dispose())
      ..ensureVisualUpdate();
  }

  /// The ad ended, was skipped or could not play.
  void finishAd() {
    if (ad == null) return;
    _closeAd();
    notifyListeners();
    _continue();
  }

  VideoBanner? _bannerAt(Duration position) {
    for (final next in config.banners ?? const <VideoBanner>[]) {
      final length = next.duration;
      if (position >= next.at &&
          (length == null || position < next.at + length) &&
          !_closedBanners.contains(next.at)) {
        return next;
      }
    }
    return null;
  }

  void closeBanner() {
    final shown = banner;
    if (shown == null) return;
    _closedBanners.add(shown.at);
    banner = null;
    notifyListeners();
  }

  void openCastPicker() {
    castPickerOpen = true;
    notifyListeners();
    config.cast?.onOpenPicker?.call();
  }

  void closeCastPicker() {
    castPickerOpen = false;
    notifyListeners();
  }

  void castTo(CastDevice device) {
    closeCastPicker();
    config.cast?.onSelect(device, _controller?.value.position ?? Duration.zero);
  }

  void _checkPreview(VideoPlayerController controller, Duration position) {
    final until = config.preview?.until;
    if (until == null || position < until) return;
    locked = true;
    // A jump past the free part goes back to its edge.
    if (position > until + const Duration(seconds: 1)) {
      controller.seekTo(until);
    }
  }

  /// A cue opens when playback runs over it, not when the viewer jumps past.
  void _checkCues(Duration position) {
    if (cue != null || position - _last > const Duration(seconds: 3)) return;
    for (final next in config.cues ?? const <VideoCue>[]) {
      if (_last < next.at && position >= next.at && _shownCues.add(next.at)) {
        cue = next;
        return;
      }
    }
  }

  void _report(Duration position, Duration duration) {
    if (position.inSeconds != _reportedSecond) {
      _reportedSecond = position.inSeconds;
      config.onProgress?.call(position, duration);
    }
    if (position >= duration) {
      if (!_completed) {
        _completed = true;
        config.onCompleted?.call();
      }
    } else if (position < duration - const Duration(seconds: 1)) {
      _completed = false;
    }
  }

  /// The viewer's answer to the resume question.
  Future<void> resume({required bool fromSavedPosition}) async {
    final saved = resumeAt;
    final controller = _controller;
    if (saved == null || controller == null) return;
    resumeAt = null;
    notifyListeners();
    if (fromSavedPosition) {
      _last = saved;
      await controller.seekTo(saved);
    }
    await controller.play();
  }

  void closeCue() {
    if (cue == null) return;
    cue = null;
    notifyListeners();
    _continue();
  }

  Future<void> skipIntro() async {
    final end = config.skipIntro?.end;
    if (end != null) await _controller?.seekTo(end);
  }

  void dismissEnd() {
    endDismissed = true;
    notifyListeners();
  }

  Future<void> replay() async {
    ended = false;
    notifyListeners();
    await _controller?.seekTo(Duration.zero);
    await _controller?.play();
  }

  @override
  void dispose() {
    _disposed = true;
    _closeAd();
    _controller?.removeListener(_update);
    _download?.removeListener(notifyListeners);
    super.dispose();
  }
}
