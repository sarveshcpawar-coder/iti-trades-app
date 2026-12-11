import 'dart:ui_web' as ui_web;

import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

/// Plays a YouTube video in the browser. YouTube's own player has a full
/// screen button, which works on a laptop and projector.
class VideoView extends StatelessWidget {
  const VideoView({super.key, required this.youtubeId});
  final String youtubeId;

  static final _registered = <String>{};

  @override
  Widget build(BuildContext context) {
    final viewType = 'yt-$youtubeId';
    if (_registered.add(viewType)) {
      ui_web.platformViewRegistry.registerViewFactory(viewType, (int id) {
        return web.HTMLIFrameElement()
          ..src = 'https://www.youtube-nocookie.com/embed/$youtubeId?rel=0'
          ..allow = 'autoplay; encrypted-media; picture-in-picture; fullscreen'
          ..allowFullscreen = true
          ..style.border = 'none'
          ..style.width = '100%'
          ..style.height = '100%';
      });
    }
    return HtmlElementView(viewType: viewType);
  }
}
