import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Plays a YouTube video inside the app on Android and iPhone.
class VideoView extends StatefulWidget {
  const VideoView({super.key, required this.youtubeId});
  final String youtubeId;

  @override
  State<VideoView> createState() => _VideoViewState();
}

class _VideoViewState extends State<VideoView> {
  late final WebViewController _c = WebViewController()
    ..setJavaScriptMode(JavaScriptMode.unrestricted)
    ..setBackgroundColor(Colors.black)
    ..loadHtmlString(
      '<!DOCTYPE html><html><head><meta name="viewport" '
      'content="width=device-width,initial-scale=1"><style>html,body{margin:0;'
      'height:100%;background:#000}iframe{border:0;width:100%;height:100%}'
      '</style></head><body><iframe src="https://www.youtube-nocookie.com/'
      'embed/${widget.youtubeId}?rel=0&playsinline=1" allow="autoplay; '
      'encrypted-media; fullscreen" allowfullscreen></iframe></body></html>',
      baseUrl: 'https://www.youtube-nocookie.com',
    );

  @override
  Widget build(BuildContext context) => WebViewWidget(controller: _c);
}
