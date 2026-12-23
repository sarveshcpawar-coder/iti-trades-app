import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Browsers turn the page themselves, so there is nothing to do.
void keepUpright({required bool phone}) {}

/// Puts the browser in full screen (for the projector), or leaves it.
Future<void> toggleFullscreen() =>
    setFullscreen(web.document.fullscreenElement == null);

/// Turns the browser's full screen on or off. Returns false when the browser
/// does not allow it. [landscape] only matters on phones.
Future<bool> setFullscreen(bool on, {bool landscape = false}) async {
  try {
    if (on) {
      await web.document.documentElement!.requestFullscreen().toDart;
    } else if (web.document.fullscreenElement != null) {
      await web.document.exitFullscreen().toDart;
    }
    return true;
  } catch (_) {
    return false;
  }
}

/// Calls [left] when the browser leaves full screen, for example with Esc.
/// Call the returned function to stop watching.
void Function() onFullscreenExit(void Function() left) {
  final listener = ((web.Event _) {
    if (web.document.fullscreenElement == null) left();
  }).toJS;
  web.document.addEventListener('fullscreenchange', listener);
  return () => web.document.removeEventListener('fullscreenchange', listener);
}
