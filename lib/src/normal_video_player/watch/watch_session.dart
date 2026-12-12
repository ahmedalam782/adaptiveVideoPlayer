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

  /// When the ad's video was first ready, for the skip countdown.
  DateTime? adShownAt;
  Timer? _adTicker;
  Duration _adLastPosition = Duration.zero;
  DateTime? _adLastMoved;

  /// An ad whose video is playing but does not move this long is dropped, so a
  /// stuck ad (for example on a TV that never starts it) cannot hold the viewer.
  static const adStallLimit = Duration(seconds: 10);

  /// Watches the video itself: one that says it plays but does not move.
  Timer? _stallTimer;
  Duration _stallPosition = Duration.zero;
  int _stalledSeconds = 0;
  int _restarts = 0;

  /// Seconds a playing video may stand still before it is started again.
  static const stallSeconds = 3;

  /// Loads the video again from [at], with a new player. Set by the player.
  /// It is the last step for a video that starting again did not move, such as
  /// one that ended on a TV that ignores a second start.
  Future<void> Function(Duration at)? reloadVideo;
  bool _reloaded = false;

  // A video started again from its end, and the moment it was.
  bool _wasCompleted = false;
  DateTime? _restartedFromEnd;
  DateTime? _lastBounceReload;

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
    if (play && !casting) {
      _controller?.play();
    }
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
    _stallTimer ??= Timer.periodic(
      const Duration(seconds: 1),
      (_) => _stallTick(),
    );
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
    _checkBounce(value);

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
      if (value.isPlaying) {
        controller.pause();
      }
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
    adShownAt = DateTime.now();
    _adLastMoved = adShownAt;
    _adLastPosition = Duration.zero;
    _adTicker?.cancel();
    _adTicker = Timer.periodic(const Duration(seconds: 1), (_) => _adTick());
    notifyListeners();
  }

  /// Once a second while an ad shows: redraws the skip countdown, which runs on
  /// the clock as well as on the ad's own position, and drops an ad that is
  /// playing but not moving.
  void _adTick() {
    if (ad == null) {
      _adTicker?.cancel();
      return;
    }
    final video = _adVideo;
    final now = DateTime.now();
    if (video != null) {
      final position = video.value.position;
      if (position != _adLastPosition || !video.value.isPlaying) {
        _adLastPosition = position;
        _adLastMoved = now;
      }
    }
    final stuck = now.difference(_adLastMoved ?? now);
    if (stuck >= adStallLimit) {
      finishAd();
      return;
    }
    notifyListeners();
  }

  /// The app came back to the front: an ad paused behind it is not stuck.
  void adResumed() => _adLastMoved = DateTime.now();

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
    _adTicker?.cancel();
    _adTicker = null;
    adShownAt = null;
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

  /// A TV that ended a video can answer a start from the beginning by saying
  /// it ended again: the position jumps back to the end a moment after it left
  /// it. When that happens within a few seconds of the start, the video is
  /// loaded again, which opens a new session on the TV.
  void _checkBounce(VideoPlayerValue value) {
    final now = DateTime.now();
    if (_wasCompleted &&
        !value.isCompleted &&
        value.position < const Duration(seconds: 2)) {
      _restartedFromEnd = now;
    } else if (value.isCompleted && !_wasCompleted) {
      final restarted = _restartedFromEnd;
      final recent = _lastBounceReload;
      if (restarted != null &&
          now.difference(restarted) < const Duration(seconds: 4) &&
          value.duration > const Duration(seconds: 10) &&
          (recent == null ||
              now.difference(recent) > const Duration(seconds: 8)) &&
          reloadVideo != null) {
        _lastBounceReload = now;
        _restartedFromEnd = null;
        reloadVideo!(Duration.zero);
      }
    }
    _wasCompleted = value.isCompleted;
  }

  /// Once a second: a video that says it plays, is not waiting for data and
  /// has not moved for [stallSeconds] is started again, at the same place.
  /// This is what gets a video going after it ended on a TV, or after the sound
  /// moved to another device, when the other side did not start it.
  void _stallTick() {
    final controller = _controller;
    if (_disposed || controller == null) return;
    final value = controller.value;
    final idle =
        !value.isInitialized ||
        !value.isPlaying ||
        value.isBuffering ||
        value.isCompleted ||
        value.duration <= Duration.zero ||
        isLive ||
        holding;
    if (idle) {
      _stalledSeconds = 0;
      _stallPosition = value.position;
      return;
    }
    if (value.position != _stallPosition) {
      _stallPosition = value.position;
      _stalledSeconds = 0;
      _restarts = 0;
      _reloaded = false;
      return;
    }
    // A video that was just started from its end and does not move: a TV that
    // ended it answers a second start with nothing, so loading it again is the
    // one thing that helps. Do it at once, with no tries that cannot work.
    final startedFromEnd =
        _restartedFromEnd != null &&
        DateTime.now().difference(_restartedFromEnd!) <
            const Duration(seconds: 15);
    if (++_stalledSeconds < (startedFromEnd ? 2 : stallSeconds)) return;
    _stalledSeconds = 0;
    if (!startedFromEnd && _restarts < 2) {
      _restarts++;
      _restart(controller);
    } else if (!_reloaded && reloadVideo != null) {
      _reloaded = true;
      reloadVideo!(value.position);
    }
  }

  Future<void> _restart(VideoPlayerController controller) async {
    final at = controller.value.position;
    await controller.pause();
    await controller.seekTo(at);
    await controller.play();
  }

  @override
  void dispose() {
    _disposed = true;
    _stallTimer?.cancel();
    _closeAd();
    _controller?.removeListener(_update);
    _download?.removeListener(notifyListeners);
    super.dispose();
  }
}
