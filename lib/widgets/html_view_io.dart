import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

/// Shows [html] on Android and iPhone. A lab page opens on [task]. What the
/// page posts to `KLab` comes to [onMessage].
class HtmlView extends StatefulWidget {
  const HtmlView({
    super.key,
    required this.name,
    required this.html,
    required this.onMessage,
    this.task,
  });
  final String name;
  final String html;
  final String? task;
  final void Function(String message) onMessage;

  @override
  State<HtmlView> createState() => _HtmlViewState();
}

class _HtmlViewState extends State<HtmlView> {
  late final WebViewController _c = _controller();

  WebViewController _controller() {
    final c = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted);
    // The app already keeps the page clear of the phone's bars. Without this
    // Android tells the page to leave that space a second time.
    final android = c.platform;
    if (android is AndroidWebViewController) {
      android.setInsetsForWebContentToIgnore(const [
        AndroidWebViewInsets.systemBars,
        AndroidWebViewInsets.displayCutout,
      ]);
    }
    c
      ..addJavaScriptChannel(
        'KLab',
        onMessageReceived: (m) => widget.onMessage(m.message),
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            final t = widget.task;
            if (t != null) c.runJavaScript("startTask('$t')");
          },
          // Stay inside the lesson: no jumping out to other websites.
          onNavigationRequest: (r) =>
              r.url.startsWith('file:') ||
                  r.url.startsWith('about:') ||
                  r.url.contains('fonts.g')
              ? NavigationDecision.navigate
              : NavigationDecision.prevent,
        ),
      );
    _show(c);
    return c;
  }

  /// Opens the page as a file, as before, so that what its labs saved on this
  /// phone is still found.
  Future<void> _show(WebViewController c) async {
    final f = File(
      '${(await getTemporaryDirectory()).path}/${widget.name}.html',
    );
    await f.writeAsString(widget.html, flush: true);
    if (mounted) await c.loadFile(f.path);
  }

  @override
  Widget build(BuildContext context) => WebViewWidget(controller: _c);
}
