import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

import 'bunny_page.dart';

export 'bunny_page.dart' show BunnyController;

/// Plays a Bunny Stream video in the browser, in an iframe.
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
  static var _n = 0;
  late final String _type = 'bunny-${_n++}';
  late final web.HTMLIFrameElement _frame;
  late final JSFunction _listener = _onMessage.toJS;

  void _onMessage(web.MessageEvent e) {
    final d = e.data.dartify();
    if (d is Map && d['kaushalyaPos'] is num) {
      final dur = d['kaushalyaDur'];
      widget.onPosition(
        (d['kaushalyaPos'] as num).toInt(),
        dur is num ? dur.toInt() : 0,
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _frame = web.HTMLIFrameElement()
      ..srcdoc = bunnyPage(widget.videoId, widget.start).toJS
      ..allow = 'autoplay; encrypted-media; picture-in-picture; fullscreen'
      ..allowFullscreen = true
      ..style.border = 'none'
      ..style.width = '100%'
      ..style.height = '100%';
    ui_web.platformViewRegistry.registerViewFactory(_type, (int id) => _frame);
    web.window.addEventListener('message', _listener);
    widget.controller.attach(
      (s, play) => _frame.contentWindow?.postMessage(
        {'kaushalyaSeek': s, 'kaushalyaPlay': play}.jsify(),
        '*'.toJS,
      ),
    );
  }

  @override
  void dispose() {
    web.window.removeEventListener('message', _listener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => HtmlElementView(viewType: _type);
}
