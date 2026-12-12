import 'dart:async';

import 'package:adaptive_video_player/adaptive_video_player.dart';
import 'package:flutter/foundation.dart';

import 'airplay.dart';
import 'cast_backend.dart';
import 'chrome_cast_backend.dart';

/// Finds TVs on the Wi-Fi and plays the video on them.
///
/// Create one, call [init] once, then pass [config] as the `cast` of your
/// `VideoConfig`. Rebuild when it changes (it is a [Listenable]):
///
/// ```dart
/// ListenableBuilder(
///   listenable: cast,
///   builder: (_, _) => AdaptiveVideoPlayer(
///     config: VideoConfig(
///       videoUrl: url,
///       cast: cast.config(url),
///     ),
///   ),
/// );
/// ```
///
/// Chromecast works on Android and iOS. On iOS the list also has an
/// "AirPlay" row that opens the system AirPlay sheet, because Apple does not
/// give apps the list of AirPlay devices. On other platforms the list stays
/// empty and the TV button shows "no devices".
class AdaptiveCastController extends ChangeNotifier {
  /// The id of the "AirPlay" row.
  static const airPlayId = 'airplay';

  final CastBackend _backend;
  final AirPlayPicker _airPlay;

  /// The text of the AirPlay row.
  final String airPlayLabel;

  /// Show the AirPlay row on iOS. Turn it off to list Chromecast only.
  final bool airPlay;

  /// How long the search runs after the viewer opens the list.
  final Duration searchFor;

  AdaptiveCastController({
    CastBackend? backend,
    AirPlayPicker? airPlayPicker,
    this.airPlayLabel = 'AirPlay',
    this.airPlay = true,
    this.searchFor = const Duration(seconds: 25),
  }) : _backend = backend ?? ChromeCastBackend(),
       _airPlay = airPlayPicker ?? AirPlayPicker();

  List<CastTarget> _found = const [];
  CastTarget? _playingOn;
  bool _tvPlaying = true;
  Object? _lastError;
  bool _ready = false;
  bool _disposed = false;
  Timer? _searchTimer;
  StreamSubscription<List<CastTarget>>? _devicesSub;
  StreamSubscription<CastRemotePhase>? _phaseSub;
  bool _everPlayed = false;

  /// Whether this device can cast at all.
  bool get supported => _backend.supported;

  /// The TV now playing, or `null` while the video plays on the phone.
  CastTarget? get playingOn => _playingOn;

  /// Why the last try failed, or `null`.
  Object? get lastError => _lastError;

  /// Call once, for example in `initState`. Safe to call again.
  Future<void> init({String appId = defaultReceiverAppId}) async {
    if (_ready || !_backend.supported) return;
    _ready = true;
    try {
      await _backend.init(appId);
    } catch (error) {
      _ready = false;
      _lastError = error;
      notifyListeners();
      return;
    }
    _devicesSub = _backend.devices.listen((list) {
      _found = list;
      _notify();
    });
    _phaseSub = _backend.phase.listen(_onPhase);
  }

  /// The id of Google's default media receiver. It plays plain video links.
  static const defaultReceiverAppId = 'CC1AD845';

  /// The `cast` of your `VideoConfig`.
  ///
  /// [videoUrl] must be a link the TV can open by itself: public, `http` or
  /// `https`, not `localhost` and not a file on the phone. [title] shows on
  /// the TV.
  CastConfig config(String videoUrl, {String? title, bool isLive = false}) {
    return CastConfig(
      devices: [
        for (final d in _found) CastDevice(id: d.id, name: d.name),
        if (_showAirPlay) CastDevice(id: airPlayId, name: airPlayLabel),
      ],
      playingOn: _playingOn == null
          ? null
          : CastDevice(id: _playingOn!.id, name: _playingOn!.name),
      isPlaying: _tvPlaying,
      onOpenPicker: _search,
      onSelect: (device, position) => _select(
        device,
        position,
        videoUrl: videoUrl,
        title: title,
        isLive: isLive,
      ),
      onStop: stop,
      onPlayPause: _togglePlay,
      onSeekBy: (offset) => _backend.seekBy(offset),
    );
  }

  bool get _showAirPlay =>
      airPlay && !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  Future<void> _search() async {
    if (!_backend.supported) return;
    await init();
    _searchTimer?.cancel();
    try {
      await _backend.startDiscovery();
    } catch (error) {
      _lastError = error;
      _notify();
      return;
    }
    _searchTimer = Timer(searchFor, () {
      _backend.stopDiscovery();
    });
  }

  Future<void> _select(
    CastDevice device,
    Duration position, {
    required String videoUrl,
    String? title,
    required bool isLive,
  }) async {
    if (device.id == airPlayId) {
      await _airPlay.show();
      return;
    }
    _lastError = null;
    try {
      final connected = await _backend.connect(device.id);
      if (!connected) {
        _lastError = StateError('The TV did not accept the connection.');
        _notify();
        return;
      }
      await _backend.load(
        videoUrl,
        contentType: contentTypeOf(videoUrl),
        position: position,
        live: isLive,
        title: title,
      );
    } catch (error) {
      _lastError = error;
      _notify();
      return;
    }
    _searchTimer?.cancel();
    _backend.stopDiscovery();
    _everPlayed = false;
    _tvPlaying = true;
    _playingOn = CastTarget(id: device.id, name: device.name);
    _notify();
  }

  Future<void> _togglePlay() async {
    if (_playingOn == null) return;
    if (_tvPlaying) {
      await _backend.pause();
    } else {
      await _backend.play();
    }
  }

  /// Stops the TV and brings the video back to the phone.
  Future<void> stop() async {
    if (_playingOn == null) return;
    _playingOn = null;
    _tvPlaying = true;
    _notify();
    try {
      await _backend.stop();
    } catch (error) {
      _lastError = error;
    }
  }

  void _onPhase(CastRemotePhase phase) {
    if (_playingOn == null) return;
    switch (phase) {
      case CastRemotePhase.playing:
        _everPlayed = true;
        _tvPlaying = true;
      case CastRemotePhase.paused:
        _tvPlaying = false;
      case CastRemotePhase.idle:
        // Idle right after loading is the TV getting ready; idle after it
        // played means the video ended there.
        if (_everPlayed) _leave();
      case CastRemotePhase.disconnected:
        _leave();
      case CastRemotePhase.loading:
        break;
    }
    _notify();
  }

  void _leave() {
    _playingOn = null;
    _tvPlaying = true;
    _everPlayed = false;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  /// The content type a TV needs for [url].
  @visibleForTesting
  static String contentTypeOf(String url) {
    final path = (Uri.tryParse(url)?.path ?? url).toLowerCase();
    if (path.endsWith('.m3u8')) return 'application/x-mpegURL';
    if (path.endsWith('.mpd')) return 'application/dash+xml';
    if (path.endsWith('.webm')) return 'video/webm';
    if (path.endsWith('.mov')) return 'video/quicktime';
    return 'video/mp4';
  }

  @override
  void dispose() {
    _disposed = true;
    _searchTimer?.cancel();
    _devicesSub?.cancel();
    _phaseSub?.cancel();
    _backend.dispose();
    super.dispose();
  }
}
