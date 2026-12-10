import 'package:material_ui/material_ui.dart';

import '../models/video_config.dart';
import '../utils/hls_master_fetch.dart';
import '../utils/hls_master_playlist.dart';

/// Builds the player at once and, for an HLS link with no `qualities`, adds
/// the playlist's own qualities to the config as soon as they are read.
class HlsQualityResolver extends StatefulWidget {
  const HlsQualityResolver({
    super.key,
    required this.config,
    required this.builder,
  });

  final VideoConfig config;
  final Widget Function(BuildContext context, VideoConfig config) builder;

  @override
  State<HlsQualityResolver> createState() => _HlsQualityResolverState();
}

class _HlsQualityResolverState extends State<HlsQualityResolver> {
  List<VideoQuality>? _found;
  String? _foundFor;

  static bool _wants(VideoConfig c) =>
      c.autoHlsQualities &&
      (c.qualities?.isEmpty ?? true) &&
      !c.isFile &&
      c.videoBytes == null &&
      (c.videoUrl.startsWith('http://') || c.videoUrl.startsWith('https://')) &&
      c.videoUrl.toLowerCase().contains('.m3u8');

  @override
  void initState() {
    super.initState();
    _read();
  }

  @override
  void didUpdateWidget(covariant HlsQualityResolver oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.config.videoUrl != widget.config.videoUrl) {
      _found = null;
      _foundFor = null;
      _read();
    }
  }

  Future<void> _read() async {
    final config = widget.config;
    if (!_wants(config)) return;
    final url = config.videoUrl;
    final body = await fetchPlaylistText(url, config.headers);
    if (!mounted || body == null || widget.config.videoUrl != url) return;
    final list = parseHlsMasterPlaylist(body, Uri.parse(url));
    if (list == null) return;
    setState(() {
      _found = list;
      _foundFor = url;
    });
  }

  @override
  Widget build(BuildContext context) {
    final config = widget.config;
    final found = _foundFor == config.videoUrl ? _found : null;
    if (found == null || !_wants(config)) {
      return widget.builder(context, config);
    }
    return widget.builder(context, config.copyWith(qualities: found));
  }
}
