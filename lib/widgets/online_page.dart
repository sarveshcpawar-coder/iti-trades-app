import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../models/content.dart';
import '../state/app_state.dart';
import 'html_view.dart';
import 'message.dart';

/// A lesson or lab page. The first opening downloads it. A lab opens on
/// [task] and sends what its Check found to [onLab]; a lesson page's ticks
/// are kept with the person's account.
class OnlinePage extends StatefulWidget {
  const OnlinePage({super.key, required this.name, this.task, this.onLab});

  /// File name in online/, without .html.
  final String name;
  final String? task;
  final void Function(String message)? onLab;

  /// Tests have no web view: they set this to false.
  static bool usePage = true;

  @override
  State<OnlinePage> createState() => _OnlinePageState();
}

class _OnlinePageState extends State<OnlinePage> {
  Future<String?>? _html;
  late AppState _app;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _app = AppScope.read(context);
    _html ??= _load();
  }

  Future<String?> _load() async {
    final html = await _app.online.load(widget.name);
    if (html == null || widget.task != null) return html;
    // The page's script reads KDONE when it starts (KTicks in anim.js).
    // A "<" would end the script tag.
    final done = jsonEncode(_app.lessonsDone[widget.name] ?? const [])
        .replaceAll('<', r'\u003c');
    return html.replaceFirst(
      '<head>',
      '<head><script>window.KDONE=$done</script>',
    );
  }

  void _onMessage(String m) {
    if (!m.startsWith('done:')) return widget.onLab?.call(m);
    try {
      _app.saveLessonsDone(widget.name, jsonDecode(m.substring(5)) as List);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<String?>(
    future: _html,
    builder: (context, snap) {
      if (snap.connectionState != ConnectionState.done) {
        return const DownloadMessage(what: 'lesson');
      }
      final html = snap.data;
      if (html == null) {
        return DownloadMessage(
          what: 'lesson',
          onRetry: () => setState(() {
            _html = _load();
          }),
        );
      }
      if (!OnlinePage.usePage) return const SizedBox.expand();
      return HtmlView(
        name: widget.name,
        html: html,
        task: widget.task,
        onMessage: _onMessage,
      );
    },
  );
}

/// The online page of [c].
String pageName(ContentItem c) => c.asset.substring('page:'.length);
