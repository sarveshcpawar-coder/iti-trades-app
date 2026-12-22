import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

/// Shows a bundled HTML page in the browser, in an iframe. A lab page opens
/// on [task] and sends what its Check found to [onLab].
class HtmlView extends StatefulWidget {
  const HtmlView({super.key, required this.asset, this.task, this.onLab});
  final String asset;
  final String? task;
  final void Function(String message)? onLab;

  @override
  State<HtmlView> createState() => _HtmlViewState();
}

class _HtmlViewState extends State<HtmlView> {
  static final _registered = <String>{};
  late final JSFunction _listener = _onMessage.toJS;

  void _onMessage(web.MessageEvent e) {
    final d = e.data.dartify();
    if (d is Map && d['kaushalyaLab'] is String) {
      widget.onLab?.call(d['kaushalyaLab'] as String);
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.onLab != null) {
      web.window.addEventListener('message', _listener);
    }
  }

  @override
  void dispose() {
    web.window.removeEventListener('message', _listener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final page = widget.task == null
        ? widget.asset
        : '${widget.asset}#${widget.task}';
    final viewType = 'html-$page';
    if (_registered.add(viewType)) {
      ui_web.platformViewRegistry.registerViewFactory(viewType, (int id) {
        return web.HTMLIFrameElement()
          ..src = 'assets/$page'
          ..style.border = 'none'
          ..style.width = '100%'
          ..style.height = '100%';
      });
    }
    return HtmlElementView(viewType: viewType);
  }
}
