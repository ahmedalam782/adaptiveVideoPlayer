import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_chrome_cast/flutter_chrome_cast.dart';

import 'cast_backend.dart';

/// Chromecast through the Google Cast SDK (Android and iOS).
class ChromeCastBackend implements CastBackend {
  final Map<String, GoogleCastDevice> _byId = {};
  StreamSubscription<List<GoogleCastDevice>>? _devicesSub;
  final _devices = StreamController<List<CastTarget>>.broadcast();
  final _phase = StreamController<CastRemotePhase>.broadcast();
  StreamSubscription<GoggleCastMediaStatus?>? _statusSub;
  StreamSubscription<GoogleCastSession?>? _sessionSub;
  bool _wired = false;

  @override
  bool get supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  Stream<List<CastTarget>> get devices => _devices.stream;

  @override
  Stream<CastRemotePhase> get phase => _phase.stream;

  @override
  Future<void> init(String appId) async {
    final options = defaultTargetPlatform == TargetPlatform.iOS
        ? IOSGoogleCastOptions(
            GoogleCastDiscoveryCriteriaInitialize.initWithApplicationID(appId),
            stopCastingOnAppTerminated: true,
          )
        : GoogleCastOptionsAndroid(
            appId: appId,
            stopCastingOnAppTerminated: true,
          );
    await GoogleCastContext.instance.setSharedInstanceWithOptions(options);
    _wire();
  }

  void _wire() {
    if (_wired) return;
    _wired = true;
    _devicesSub = GoogleCastDiscoveryManager.instance.devicesStream.listen((
      list,
    ) {
      _byId
        ..clear()
        ..addEntries(list.map((d) => MapEntry(d.deviceID, d)));
      _devices.add([
        for (final d in list)
          CastTarget(id: d.deviceID, name: d.friendlyName),
      ]);
    });
    _statusSub = GoogleCastRemoteMediaClient.instance.mediaStatusStream.listen((
      status,
    ) {
      _phase.add(_phaseOf(status?.playerState));
    });
    _sessionSub = GoogleCastSessionManager.instance.currentSessionStream.listen(
      (session) {
        if (session == null) _phase.add(CastRemotePhase.disconnected);
      },
    );
  }

  static CastRemotePhase _phaseOf(CastMediaPlayerState? state) {
    switch (state) {
      case CastMediaPlayerState.playing:
        return CastRemotePhase.playing;
      case CastMediaPlayerState.paused:
        return CastRemotePhase.paused;
      case CastMediaPlayerState.buffering:
      case CastMediaPlayerState.loading:
        return CastRemotePhase.loading;
      case CastMediaPlayerState.idle:
      case CastMediaPlayerState.unknown:
      case null:
        return CastRemotePhase.idle;
    }
  }

  @override
  Future<void> startDiscovery() =>
      GoogleCastDiscoveryManager.instance.startDiscovery();

  @override
  Future<void> stopDiscovery() =>
      GoogleCastDiscoveryManager.instance.stopDiscovery();

  @override
  Future<bool> connect(String deviceId) async {
    final device = _byId[deviceId];
    if (device == null) return false;
    return GoogleCastSessionManager.instance.startSessionWithDevice(device);
  }

  @override
  Future<void> load(
    String url, {
    required String contentType,
    required Duration position,
    required bool live,
    String? title,
  }) {
    final streamType = live
        ? CastMediaStreamType.live
        : CastMediaStreamType.buffered;
    final ios = defaultTargetPlatform == TargetPlatform.iOS;
    final metadata =
        title == null ? null : GoogleCastGenericMediaMetadata(title: title);
    final GoogleCastMediaInformation info = ios
        ? GoogleCastMediaInformationIOS(
            contentId: url,
            streamType: streamType,
            contentUrl: Uri.parse(url),
            contentType: contentType,
            metadata: metadata,
          )
        : GoogleCastMediaInformationAndroid(
            contentId: url,
            streamType: streamType,
            contentUrl: Uri.parse(url),
            contentType: contentType,
            metadata: metadata,
          );
    return GoogleCastRemoteMediaClient.instance.loadMedia(
      info,
      autoPlay: true,
      playPosition: live ? Duration.zero : position,
    );
  }

  @override
  Future<void> play() => GoogleCastRemoteMediaClient.instance.play();

  @override
  Future<void> pause() => GoogleCastRemoteMediaClient.instance.pause();

  @override
  Future<void> seekBy(Duration offset) {
    final target = GoogleCastRemoteMediaClient.instance.playerPosition + offset;
    final to = target.isNegative ? Duration.zero : target;
    return GoogleCastRemoteMediaClient.instance.seek(
      GoogleCastMediaSeekOption(position: to),
    );
  }

  @override
  Future<void> stop() async {
    await GoogleCastSessionManager.instance.endSessionAndStopCasting();
  }

  @override
  Future<void> dispose() async {
    await _devicesSub?.cancel();
    await _statusSub?.cancel();
    await _sessionSub?.cancel();
    await _devices.close();
    await _phase.close();
  }
}
