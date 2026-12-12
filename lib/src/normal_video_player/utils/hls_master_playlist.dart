import '../models/video_quality.dart';

/// Reads the qualities from an HLS master playlist.
///
/// Each `#EXT-X-STREAM-INF` line becomes one [VideoQuality] that points at that
/// rendition's own playlist. The first item is "Auto", the master playlist
/// itself, so the player keeps switching by bandwidth until the viewer picks one.
///
/// Returns null when [body] is not a master playlist (a media playlist has no
/// renditions), when it lists fewer than two renditions, or when its sound is
/// in separate playlists.
List<VideoQuality>? parseHlsMasterPlaylist(
  String body,
  Uri masterUrl, {
  String autoTitle = 'Auto',
}) {
  final lines = body.split(RegExp(r'\r?\n'));
  if (lines.isEmpty || !lines.first.trim().startsWith('#EXTM3U')) return null;

  // Sound kept in a playlist of its own is joined to the picture by the master
  // playlist only: a rendition opened by itself would play silently. Such a
  // stream gets no list, and the player goes on adapting by itself.
  final soundApart = lines.any(
    (l) =>
        l.startsWith('#EXT-X-MEDIA:') &&
        l.contains('TYPE=AUDIO') &&
        l.contains('URI='),
  );
  if (soundApart) return null;

  final items = <_Rendition>[];
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i].trim();
    if (!line.startsWith('#EXT-X-STREAM-INF:')) continue;
    final attrs = _attributes(line.substring('#EXT-X-STREAM-INF:'.length));
    // The rendition's address is the next line that is not a tag or blank.
    String? uri;
    for (var j = i + 1; j < lines.length; j++) {
      final next = lines[j].trim();
      if (next.isEmpty || next.startsWith('#')) {
        if (next.startsWith('#EXT-X-STREAM-INF:')) break;
        continue;
      }
      uri = next;
      break;
    }
    if (uri == null) continue;

    final resolution = RegExp(r'^(\d+)x(\d+)$')
        .firstMatch(attrs['RESOLUTION'] ?? '');
    final height = resolution == null ? 0 : int.parse(resolution.group(2)!);
    final bandwidth =
        int.tryParse(attrs['AVERAGE-BANDWIDTH'] ?? '') ??
        int.tryParse(attrs['BANDWIDTH'] ?? '') ??
        0;
    items.add(
      _Rendition(
        url: masterUrl.resolve(uri).toString(),
        height: height,
        bandwidth: bandwidth,
        name: attrs['NAME'],
      ),
    );
  }

  // Audio-only renditions are no picture quality: when the playlist also has
  // video renditions, picking one would only give a black screen.
  final withPicture = items.where((r) => r.height > 0).toList();
  if (withPicture.length >= 2) {
    items
      ..clear()
      ..addAll(withPicture);
  }

  // Same picture size listed twice (for example by codec): keep the best one.
  final byTitle = <String, _Rendition>{};
  for (final r in items) {
    final key = r.title;
    final old = byTitle[key];
    if (old == null || r.bandwidth > old.bandwidth) byTitle[key] = r;
  }
  final sorted = byTitle.values.toList()
    ..sort((a, b) {
      final byHeight = b.height.compareTo(a.height);
      return byHeight != 0 ? byHeight : b.bandwidth.compareTo(a.bandwidth);
    });
  if (sorted.length < 2) return null;

  return <VideoQuality>[
    VideoQuality(title: autoTitle, url: masterUrl.toString()),
    for (final r in sorted)
      VideoQuality(title: r.title, url: r.url, note: r.note),
  ];
}

class _Rendition {
  _Rendition({
    required this.url,
    required this.height,
    required this.bandwidth,
    this.name,
  });

  final String url;
  final int height;
  final int bandwidth;
  final String? name;

  String get title {
    if (height > 0) return '${height}p';
    if (name != null && name!.isNotEmpty) return name!;
    return bandwidth > 0 ? '${(bandwidth / 1000).round()} kbps' : 'Stream';
  }

  String? get note =>
      height > 0 && bandwidth > 0 ? '${(bandwidth / 1000).round()} kbps' : null;
}

Map<String, String> _attributes(String text) {
  final map = <String, String>{};
  final pattern = RegExp(r'([A-Z0-9-]+)=("[^"]*"|[^,]*)');
  for (final m in pattern.allMatches(text)) {
    var value = m.group(2)!;
    if (value.startsWith('"') && value.endsWith('"') && value.length >= 2) {
      value = value.substring(1, value.length - 1);
    }
    map[m.group(1)!] = value;
  }
  return map;
}
