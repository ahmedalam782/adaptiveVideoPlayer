part of 'cases.dart';

/// Ads, a banner, saving for later and a device check.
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
      title: _say(context, 'Ads and offline', 'إعلانات وتنزيل'),
      note: _say(
        context,
        'Press play for an ad, then a banner and a second ad. The device '
            'check is a stand-in for your own library.',
        'دوس تشغيل: إعلان، وبعدين بانر وإعلان تاني. فحص الجهاز هنا تمثيل '
            'لمكتبتك إنت.',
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
        drm: DrmConfig(
          licenseUrl: 'https://example.com/licence',
          check: (_) async => !_denied,
        ),
        onAnalyticsEvent: kit.log,
      ),
    );
  }
}
