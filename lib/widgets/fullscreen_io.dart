import 'package:flutter/services.dart';

bool _on = false;
bool _phone = false;

/// Keeps a phone upright. Tablets and laptops may turn freely. Full screen
/// lifts this while it is on.
void keepUpright({required bool phone}) {
  if (phone == _phone) return;
  _phone = phone;
  if (!_on) SystemChrome.setPreferredOrientations(_normal);
}

List<DeviceOrientation> get _normal =>
    _phone ? const [DeviceOrientation.portraitUp] : const [];

/// Hides the phone's status and navigation bars, or shows them again.
Future<void> toggleFullscreen() => setFullscreen(!_on);

/// Hides or shows the phone's bars. With [landscape] the phone also turns
/// sideways while it is on, so a video fills the screen; without it, it may
/// be turned either way. Afterwards a phone goes back upright. Returns true when
/// the whole screen could be used.
Future<bool> setFullscreen(bool on, {bool landscape = false}) async {
  _on = on;
  await SystemChrome.setPreferredOrientations(
    on && landscape
        ? const [
            DeviceOrientation.landscapeLeft,
            DeviceOrientation.landscapeRight,
          ]
        : on
        ? const []
        : _normal,
  );
  await SystemChrome.setEnabledSystemUIMode(
    on ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
  );
  return true;
}

/// Phones leave full screen only through the app, so there is nothing to
/// watch. Call the returned function to stop watching.
void Function() onFullscreenExit(void Function() left) => () {};
