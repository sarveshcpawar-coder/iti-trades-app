import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

import 'bunny_page.dart';

export 'bunny_page.dart' show BunnyController;

/// Plays a Bunny Stream video on Android and iPhone.
class BunnyPlayer extends StatefulWidget {
  const BunnyPlayer({
    super.key,
    required this.videoId,
    required this.start,
    required this.controller,
    required this.onPosition,
    this.onFullscreen,
  });
  final String videoId;
  final int start;
  final BunnyController controller;
  final void Function(int seconds, int duration) onPosition;

  /// The player's own full-screen button was pressed (Android only: elsewhere
  /// the system shows the full screen itself).
  final void Function(bool on)? onFullscreen;

  @override
  State<BunnyPlayer> createState() => _BunnyPlayerState();
}

class _BunnyPlayerState extends State<BunnyPlayer> {
  late final WebViewController _c = WebViewController()
    ..setJavaScriptMode(JavaScriptMode.unrestricted)
    ..setBackgroundColor(Colors.black)
    ..addJavaScriptChannel(
      'KPlayer',
      onMessageReceived: (m) {
        final p = m.message.split('/').map(int.tryParse).toList();
        if (p.length == 2 && p[0] != null) widget.onPosition(p[0]!, p[1] ?? 0);
      },
    )
    // The base address is what Bunny sees as the website (for "Allowed
    // domains").
    ..loadHtmlString(
      bunnyPage(widget.videoId, widget.start),
      baseUrl: 'https://kaushalyaskillapp.in/',
    );

  /// What the player wants to show in its own full screen.
  Widget? _fullView;

  @override
  void initState() {
    super.initState();
    widget.controller.attach((s, play) => _c.runJavaScript('seek($s,$play)'));
    final android = _c.platform;
    if (android is AndroidWebViewController) {
      android.setCustomWidgetCallbacks(
        onShowCustomWidget: (view, hide) {
          widget.controller.leaveFullscreen = hide;
          if (mounted) setState(() => _fullView = view);
          widget.onFullscreen?.call(true);
        },
        onHideCustomWidget: () {
          widget.controller.leaveFullscreen = null;
          if (!mounted) return;
          setState(() => _fullView = null);
          widget.onFullscreen?.call(false);
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      WebViewWidget(controller: _c),
      ?_fullView,
    ],
  );
}
