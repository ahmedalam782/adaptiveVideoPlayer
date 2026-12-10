import 'package:flutter/widgets.dart';

/// A video ad of yours, played before the video or at a time inside it.
///
/// Each one plays once. Jumping past several plays only the last of them. If it
/// cannot load, the video goes on without it.
class VideoAd {
  final String url;

  /// When it plays; zero is before the video.
  final Duration at;

  /// When the viewer may skip it. `null` means it cannot be skipped.
  final Duration? skipAfter;

  /// The ad itself was tapped.
  final VoidCallback? onTap;

  const VideoAd({
    required this.url,
    this.at = Duration.zero,
    this.skipAfter = const Duration(seconds: 5),
    this.onTap,
  });
}

/// Your own banner over the video, with a close button.
class VideoBanner {
  final Duration at;

  /// How long it stays. `null` keeps it until the viewer closes it.
  final Duration? duration;

  final WidgetBuilder builder;

  const VideoBanner({
    required this.builder,
    this.at = Duration.zero,
    this.duration,
  });
}

/// A screen the video can be sent to, as found by your casting library.
class CastDevice {
  final String id;
  final String name;

  const CastDevice({required this.id, required this.name});
}

/// Playing on a TV. The package draws the button, the list of devices and the
/// "playing on" screen; your Chromecast or AirPlay library does the casting.
///
/// Pass a new [CastConfig] as devices are found and as the TV changes.
class CastConfig {
  final List<CastDevice> devices;

  /// The device now playing, or `null` while the video plays here.
  final CastDevice? playingOn;

  /// Whether the TV is playing or paused.
  final bool isPlaying;

  /// The viewer chose a device; start it from [position].
  final void Function(CastDevice device, Duration position) onSelect;

  final VoidCallback onStop;
  final VoidCallback? onPlayPause;

  /// The ten second buttons, as a jump from where the TV is.
  final void Function(Duration offset)? onSeekBy;

  /// The device list was opened, a good time to search again.
  final VoidCallback? onOpenPicker;

  const CastConfig({
    required this.onSelect,
    required this.onStop,
    this.devices = const [],
    this.playingOn,
    this.isPlaying = true,
    this.onPlayPause,
    this.onSeekBy,
    this.onOpenPicker,
  });
}

/// Asks you whether this device may play the video, before it plays.
///
/// The package does not decrypt or protect anything: [check] is yours, usually
/// a call to your licence server or DRM library.
class DrmConfig {
  final String licenseUrl;

  /// Answer `false`, or throw, to show "this device is not allowed".
  final Future<bool> Function(String licenseUrl) check;

  const DrmConfig({required this.licenseUrl, required this.check});
}
