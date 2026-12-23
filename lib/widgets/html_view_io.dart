import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

/// Shows a bundled HTML page on Android and iPhone. A lab page opens on
/// [task] and sends what its Check found to [onLab].
class HtmlView extends StatefulWidget {
  const HtmlView({super.key, required this.asset, this.task, this.onLab});
  final String asset;
  final String? task;
  final void Function(String message)? onLab;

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
    if (widget.onLab != null) {
      c.addJavaScriptChannel(
        'KLab',
        onMessageReceived: (m) => widget.onLab?.call(m.message),
      );
    }
    return c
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
      )
      ..loadFlutterAsset(widget.asset);
  }

  @override
  Widget build(BuildContext context) => WebViewWidget(controller: _c);
}
