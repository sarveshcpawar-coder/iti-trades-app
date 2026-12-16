import 'package:flutter/services.dart';

bool _on = false;

/// Hides the phone's status and navigation bars, or shows them again.
Future<void> toggleFullscreen() async {
  _on = !_on;
  await SystemChrome.setEnabledSystemUIMode(
    _on ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
  );
}

bool get isFullscreen => _on;
