import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Puts the browser in full screen (for the projector), or leaves it.
Future<void> toggleFullscreen() async {
  if (web.document.fullscreenElement != null) {
    await web.document.exitFullscreen().toDart;
  } else {
    await web.document.documentElement?.requestFullscreen().toDart;
  }
}

bool get isFullscreen => web.document.fullscreenElement != null;
