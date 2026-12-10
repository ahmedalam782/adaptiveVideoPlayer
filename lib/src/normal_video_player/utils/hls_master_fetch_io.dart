import 'dart:convert';
import 'dart:io';

/// Reads the text at [url], or null when it cannot be read.
Future<String?> fetchPlaylistText(
  String url,
  Map<String, String>? headers,
) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 4);
  try {
    final request = await client.getUrl(Uri.parse(url));
    headers?.forEach(request.headers.set);
    final response = await request.close().timeout(const Duration(seconds: 5));
    if (response.statusCode != 200) return null;
    return await response
        .transform(utf8.decoder)
        .join()
        .timeout(const Duration(seconds: 5));
  } catch (_) {
    return null;
  } finally {
    client.close(force: true);
  }
}
