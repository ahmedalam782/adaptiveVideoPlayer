import 'package:adaptive_video_player/src/normal_video_player/utils/hls_master_playlist.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final master = Uri.parse('https://cdn.example.com/video/master.m3u8');

  test('lists the renditions, best first, with Auto on top', () {
    const body = '''#EXTM3U
#EXT-X-STREAM-INF:BANDWIDTH=800000,RESOLUTION=640x360
360/index.m3u8
#EXT-X-STREAM-INF:BANDWIDTH=2800000,RESOLUTION=1280x720,CODECS="avc1.4d401f,mp4a.40.2"
720/index.m3u8
#EXT-X-STREAM-INF:BANDWIDTH=5000000,RESOLUTION=1920x1080
https://other.example.com/1080.m3u8
''';
    final list = parseHlsMasterPlaylist(body, master)!;
    expect(list.map((q) => q.title), ['Auto', '1080p', '720p', '360p']);
    expect(list.first.url, master.toString());
    expect(list[1].url, 'https://other.example.com/1080.m3u8');
    expect(list[2].url, 'https://cdn.example.com/video/720/index.m3u8');
    expect(list[2].note, '2800 kbps');
  });

  test('keeps the best of two renditions with the same size', () {
    const body = '''#EXTM3U
#EXT-X-STREAM-INF:BANDWIDTH=1000000,RESOLUTION=1280x720
a.m3u8
#EXT-X-STREAM-INF:BANDWIDTH=3000000,RESOLUTION=1280x720
b.m3u8
#EXT-X-STREAM-INF:BANDWIDTH=500000,RESOLUTION=640x360
c.m3u8
''';
    final list = parseHlsMasterPlaylist(body, master)!;
    expect(list.map((q) => q.title), ['Auto', '720p', '360p']);
    expect(list[1].url, endsWith('/b.m3u8'));
  });

  test('uses NAME or the bitrate when there is no resolution', () {
    const body = '''#EXTM3U
#EXT-X-STREAM-INF:BANDWIDTH=128000,NAME="Low"
low.m3u8
#EXT-X-STREAM-INF:BANDWIDTH=256000
high.m3u8
''';
    final list = parseHlsMasterPlaylist(body, master)!;
    expect(list.map((q) => q.title), containsAll(['Low', '256 kbps']));
  });

  test('a media playlist or one rendition gives no list', () {
    expect(
      parseHlsMasterPlaylist('#EXTM3U\n#EXTINF:6,\nseg.ts\n', master),
      isNull,
    );
    expect(
      parseHlsMasterPlaylist(
        '#EXTM3U\n#EXT-X-STREAM-INF:BANDWIDTH=1,RESOLUTION=1x1\na.m3u8\n',
        master,
      ),
      isNull,
    );
    expect(parseHlsMasterPlaylist('<html></html>', master), isNull);
  });

  test('sound in its own playlist gives no list', () {
    const body = '''#EXTM3U
#EXT-X-MEDIA:TYPE=AUDIO,GROUP-ID="a",NAME="English",URI="audio.m3u8"
#EXT-X-STREAM-INF:BANDWIDTH=3000000,RESOLUTION=1280x720,AUDIO="a"
720.m3u8
#EXT-X-STREAM-INF:BANDWIDTH=1000000,RESOLUTION=640x360,AUDIO="a"
360.m3u8
''';
    expect(parseHlsMasterPlaylist(body, master), isNull);
  });
}
