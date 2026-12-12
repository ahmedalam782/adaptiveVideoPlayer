/// A screen the video can be sent to.
class CastTarget {
  final String id;
  final String name;

  const CastTarget({required this.id, required this.name});

  @override
  bool operator ==(Object other) =>
      other is CastTarget && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);
}

/// What the TV is doing, as the controller needs to know it.
enum CastRemotePhase {
  /// Nothing is loaded, or the video finished on the TV.
  idle,
  loading,
  playing,
  paused,

  /// The phone lost the TV, or the viewer stopped casting from another place.
  disconnected,
}

/// The casting engine under [AdaptiveCastController].
///
/// The real one talks to the Google Cast SDK. Tests pass a fake, so the logic
/// can be checked without a TV.
abstract class CastBackend {
  /// `false` on platforms with no casting (web, desktop, Linux).
  bool get supported;

  Future<void> init(String appId);

  /// Devices found on the Wi-Fi, each time the list changes.
  Stream<List<CastTarget>> get devices;

  Future<void> startDiscovery();
  Future<void> stopDiscovery();

  /// Starts a session on [deviceId]. `false` when the TV did not accept.
  Future<bool> connect(String deviceId);

  /// Plays [url] on the connected TV, from [position].
  Future<void> load(
    String url, {
    required String contentType,
    required Duration position,
    required bool live,
    String? title,
  });

  Future<void> play();
  Future<void> pause();
  Future<void> seekBy(Duration offset);

  /// Ends the session and stops the TV.
  Future<void> stop();

  Stream<CastRemotePhase> get phase;

  Future<void> dispose();
}
