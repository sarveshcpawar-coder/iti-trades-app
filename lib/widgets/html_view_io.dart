import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Shows a bundled HTML page on Android and iPhone.
class HtmlView extends StatefulWidget {
  const HtmlView({super.key, required this.asset});
  final String asset;

  @override
  State<HtmlView> createState() => _HtmlViewState();
}

class _HtmlViewState extends State<HtmlView> {
  late final WebViewController _c = WebViewController()
    ..setJavaScriptMode(JavaScriptMode.unrestricted)
    ..setNavigationDelegate(
      NavigationDelegate(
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

  @override
  Widget build(BuildContext context) => WebViewWidget(controller: _c);
}
