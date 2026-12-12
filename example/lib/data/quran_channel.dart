import 'dart:convert';
import 'dart:io';

/// Finds a working address for the Quran channel.
///
/// Two places are asked, in this order:
/// 1. Aloula, the Saudi Quran TV channel. Its stream keeps hours of the past,
///    so the viewer can seek back. Its address carries a token that stops
///    working after a short time, so it is asked for each time.
/// 2. mp3quran.net, which lists its live channels in a public API. It keeps
///    only a few seconds of the past.
///
/// Each address is opened once to see that it answers before it is used.
/// Needs `dart:io`, so it runs on Android, iOS and desktop, not on the web.
Future<String> fetchQuranChannelUrl() async {
  final errors = <String>[];
  for (final source in [_fromAloula, _fromMp3Quran]) {
    try {
      final url = await source();
      if (await _answers(url)) return url;
      errors.add('$url did not answer');
    } catch (e) {
      errors.add('$e');
    }
  }
  throw HttpException('No Quran channel address works: ${errors.join('; ')}');
}

Future<String> _fromMp3Quran() async {
  final body = await _get(
    Uri.parse('https://mp3quran.net/api/v3/live-tv?language=ar'),
  );
  final channels = (jsonDecode(body) as Map)['livetv'] as List;
  for (final channel in channels) {
    if ((channel as Map)['id'] == 3) return channel['url'] as String;
  }
  throw const HttpException('mp3quran has no Quran channel');
}

Future<String> _fromAloula() async {
  final body = await _get(
    Uri.parse('https://aloula.faulio.com/api/v1.1/channels/7/player'),
    headers: {
      'Origin': 'https://aloula.sba.sa',
      'Referer': 'https://aloula.sba.sa/',
    },
  );
  final streams = (jsonDecode(body) as Map)['streams'] as Map;
  final hls = streams['hls'] as String?;
  if (hls == null || hls.isEmpty) {
    throw const HttpException('Aloula sent no stream address');
  }
  return hls;
}

Future<bool> _answers(String url) async {
  try {
    await _get(Uri.parse(url));
    return true;
  } catch (_) {
    return false;
  }
}

Future<String> _get(Uri uri, {Map<String, String> headers = const {}}) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
  try {
    final request = await client.getUrl(uri);
    headers.forEach(request.headers.set);
    final response = await request.close().timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw HttpException('${response.statusCode} from ${uri.host}');
    }
    return await response.transform(utf8.decoder).join();
  } finally {
    client.close();
  }
}
