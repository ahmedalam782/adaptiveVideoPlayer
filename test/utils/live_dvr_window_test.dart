import 'package:adaptive_video_player/src/normal_video_player/utils/live_dvr_window.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads the first sequence and the length of each segment', () {
    const body = '''#EXTM3U
#EXT-X-TARGETDURATION:7
#EXT-X-MEDIA-SEQUENCE:1080231
#EXTINF:6,
a.ts
#EXTINF:6.5,
b.ts
''';
    final window = parseMediaPlaylistWindow(body)!;
    expect(window.firstSequence, 1080231);
    expect(window.durations, [6.0, 6.5]);
    expect(window.total, 12.5);
    expect(window.ended, isFalse);
  });

  test('a finished playlist and a master playlist are not a live window', () {
    expect(
      parseMediaPlaylistWindow('#EXTM3U\n#EXTINF:6,\na.ts\n#EXT-X-ENDLIST\n')!
          .ended,
      isTrue,
    );
    expect(
      parseMediaPlaylistWindow(
        '#EXTM3U\n#EXT-X-STREAM-INF:BANDWIDTH=1\nlow.m3u8\n',
      ),
      isNull,
    );
  });

  test('the first rendition is resolved against the master address', () {
    final url = firstVariantOf(
      '#EXTM3U\n#EXT-X-STREAM-INF:BANDWIDTH=1\nhd/chunks.m3u8\n',
      Uri.parse('https://x.test/live/master.m3u8'),
    );
    expect(url.toString(), 'https://x.test/live/hd/chunks.m3u8');
  });

  test('the live edge is the last 45 seconds of the window', () {
    const window = LiveWindow(
      start: Duration(seconds: 100),
      end: Duration(seconds: 700),
    );
    expect(window.length, const Duration(seconds: 600));
    expect(window.isAtEdge(const Duration(seconds: 690)), isTrue);
    expect(window.isAtEdge(const Duration(seconds: 300)), isFalse);
  });
}
