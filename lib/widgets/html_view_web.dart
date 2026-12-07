import 'dart:ui_web' as ui_web;

import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

/// Shows a bundled HTML page in the web preview, in an iframe.
class HtmlView extends StatelessWidget {
  const HtmlView({super.key, required this.asset});
  final String asset;

  static final _registered = <String>{};

  @override
  Widget build(BuildContext context) {
    final viewType = 'html-$asset';
    if (_registered.add(viewType)) {
      ui_web.platformViewRegistry.registerViewFactory(viewType, (int id) {
        return web.HTMLIFrameElement()
          ..src = 'assets/$asset'
          ..style.border = 'none'
          ..style.width = '100%'
          ..style.height = '100%';
      });
    }
    return HtmlElementView(viewType: viewType);
  }
}
