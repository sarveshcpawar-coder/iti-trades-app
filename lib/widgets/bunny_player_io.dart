import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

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
  });
  final String videoId;
  final int start;
  final BunnyController controller;
  final void Function(int seconds, int duration) onPosition;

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

  @override
  void initState() {
    super.initState();
    widget.controller.attach((s) => _c.runJavaScript('seek($s)'));
  }

  @override
  Widget build(BuildContext context) => WebViewWidget(controller: _c);
}
