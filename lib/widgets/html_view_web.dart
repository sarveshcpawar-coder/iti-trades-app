import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

/// Shows [html] in the browser, in an iframe. A lab page opens on [task].
/// What the page posts as `kaushalyaLab` comes to [onMessage].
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
  static var _n = 0;
  late final JSFunction _listener = _onMessage.toJS;
  late final String _viewType = 'html-${widget.name}-${_n++}';
  late final String _url = web.URL.createObjectURL(
    web.Blob(
      [widget.html.toJS].toJS,
      web.BlobPropertyBag(type: 'text/html;charset=utf-8'),
    ),
  );

  void _onMessage(web.MessageEvent e) {
    final d = e.data.dartify();
    if (d is Map && d['kaushalyaLab'] is String) {
      widget.onMessage(d['kaushalyaLab'] as String);
    }
  }

  @override
  void initState() {
    super.initState();
    web.window.addEventListener('message', _listener);
    final page = widget.task == null ? _url : '$_url#${widget.task}';
    ui_web.platformViewRegistry.registerViewFactory(
      _viewType,
      (int id) => web.HTMLIFrameElement()
        ..src = page
        ..style.border = 'none'
        ..style.width = '100%'
        ..style.height = '100%',
    );
  }

  @override
  void dispose() {
    web.window.removeEventListener('message', _listener);
    web.URL.revokeObjectURL(_url);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => HtmlElementView(viewType: _viewType);
}
