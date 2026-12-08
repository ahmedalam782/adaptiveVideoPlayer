part of 'cases.dart';

/// Ads, a banner, playing on a TV, saving for later and a device check.
class ExtrasCase extends StatefulWidget {
  const ExtrasCase({super.key});

  @override
  State<ExtrasCase> createState() => _ExtrasCaseState();
}

class _ExtrasCaseState extends State<ExtrasCase> {
  late final _download = VideoDownload(
    url: Samples.oceans,
    title: 'Oceans',
    savePath: () => savePath('oceans.mp4'),
  );

  // Stands for what your casting library reports.
  CastDevice? _tv;
  bool _tvPlaying = true;
  bool _denied = false;

  @override
  void dispose() {
    _download.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = _playerText(context);
    return CasePage(
      title: _say(context, 'Ads, TV and offline', 'إعلانات وتلفزيون وتنزيل'),
      note: _say(
        context,
        'Press play for an ad, then a banner and a second ad. The TV list and '
            'the device check are stand-ins for your own libraries.',
        'دوس تشغيل: إعلان، وبعدين بانر وإعلان تاني. قايمة التلفزيون وفحص الجهاز '
            'هنا تمثيل لمكتباتك إنت.',
      ),
      text: text,
      playerKey: _denied,
      controls: [
        _Toggle(
          _say(context, 'Refuse this device', 'ارفض الجهاز ده'),
          _denied,
          (value) => setState(() => _denied = value),
        ),
        SizedBox(
          width: 420,
          child: AdaptiveDownloadList(
            text: text,
            downloads: [_download],
            onPlay: (download) => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => CasePage(
                  title: _say(context, 'Saved video', 'الفيديو المتحمّل'),
                  note: download.path!,
                  text: text,
                  config: (kit) => VideoConfig(
                    videoUrl: download.path!,
                    isFile: true,
                    onAnalyticsEvent: kit.log,
                    playerConfig: YouTubePlayerConfig(text: kit.text),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
      config: (kit) => VideoConfig(
        videoUrl: Samples.oceans,
        title: 'Oceans',
        playerConfig: YouTubePlayerConfig(text: kit.text),
        download: _download,
        ads: [
          VideoAd(
            url: Samples.bunny360,
            skipAfter: const Duration(seconds: 3),
            onTap: () => kit.log('ad tapped'),
          ),
          const VideoAd(url: Samples.bunny360, at: Duration(seconds: 20)),
        ],
        banners: [
          VideoBanner(
            at: const Duration(seconds: 4),
            duration: const Duration(seconds: 12),
            builder: (_) =>
                Text(_say(context, 'Your own banner', 'بانر من عندك')),
          ),
        ],
        cast: CastConfig(
          devices: [
            CastDevice(
              id: 'living',
              name: _say(context, 'Living room TV', 'تلفزيون الصالة'),
            ),
            const CastDevice(id: 'apple', name: 'Apple TV'),
          ],
          playingOn: _tv,
          isPlaying: _tvPlaying,
          onSelect: (device, position) {
            kit.log('cast', {'to': device.id, 'at': position.inSeconds});
            setState(() => _tv = device);
          },
          onStop: () => setState(() => _tv = null),
          onPlayPause: () => setState(() => _tvPlaying = !_tvPlaying),
          onSeekBy: (offset) => kit.log('tv seek', {'by': offset.inSeconds}),
        ),
        drm: DrmConfig(
          licenseUrl: 'https://example.com/licence',
          check: (_) async => !_denied,
        ),
        onAnalyticsEvent: kit.log,
      ),
    );
  }
}
