import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Downloads [url] as text, or null on any failure.
Future<String?> fetchText(String url) async {
  try {
    final res = await web.window.fetch(url.toJS).toDart;
    if (res.status != 200) return null;
    return (await res.text().toDart).toDart;
  } catch (_) {
    return null;
  }
}
