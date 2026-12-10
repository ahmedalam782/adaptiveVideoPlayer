/// Represents a video stream quality/resolution (e.g. 1080p, 720p, Auto) (SRP)
class VideoQuality {
  final String title;
  final String url;

  /// Whether this specific quality/source is a live stream.
  ///
  /// The player is live when this or [VideoConfig.isLive] is `true`.
  final bool isLive;

  /// A short remark beside the title in the list, such as "HD" or "Data saver".
  final String? note;

  const VideoQuality({
    required this.title,
    required this.url,
    this.isLive = false,
    this.note,
  });
}
