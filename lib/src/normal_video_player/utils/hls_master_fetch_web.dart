import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Reads the text at [url], or null when it cannot be read (for example when
/// the server does not allow this site to read it).
Future<String?> fetchPlaylistText(
  String url,
  Map<String, String>? headers,
) async {
  try {
    final init = web.RequestInit(method: 'GET');
    if (headers != null && headers.isNotEmpty) {
      final h = web.Headers();
      headers.forEach((k, v) => h.append(k, v));
      init.headers = h;
    }
    final response = await web.window
        .fetch(url.toJS, init)
        .toDart
        .timeout(const Duration(seconds: 5));
    if (!response.ok) return null;
    final text = await response.text().toDart.timeout(
      const Duration(seconds: 5),
    );
    return text.toDart;
  } catch (_) {
    return null;
  }
}
