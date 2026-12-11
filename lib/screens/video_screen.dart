import 'package:material_ui/material_ui.dart';

import '../models/videos.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/fullscreen.dart';
import '../widgets/video_view.dart';

/// Plays one saved video on a dark stage, with a Full screen button for the
/// projector.
class VideoScreen extends StatelessWidget {
  const VideoScreen({super.key, required this.video});
  final VideoLink video;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: K.ink,
    body: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: Row(
              children: [
                SquareButton(
                  icon: Icons.arrow_back,
                  onTap: () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    video.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: K.serifStyle(20, color: Colors.white),
                  ),
                ),
                const FullscreenButton(dark: true),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: VideoView(youtubeId: video.youtubeId),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Full screen toggle, for showing lessons and videos on a projector.
class FullscreenButton extends StatelessWidget {
  const FullscreenButton({super.key, this.dark = false});
  final bool dark;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 8),
    child: InkChip(
      'Full screen',
      key: const Key('fullscreen'),
      color: dark ? K.sun : K.paper,
      onTap: toggleFullscreen,
    ),
  );
}

/// Asks for a title and a YouTube link, then saves the video.
Future<void> showAddVideo(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: K.cream,
  constraints: const BoxConstraints(maxWidth: 560),
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
  ),
  builder: (_) => const _AddVideoSheet(),
);

class _AddVideoSheet extends StatefulWidget {
  const _AddVideoSheet();

  @override
  State<_AddVideoSheet> createState() => _AddVideoSheetState();
}

class _AddVideoSheetState extends State<_AddVideoSheet> {
  final _title = TextEditingController();
  final _link = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _link.dispose();
    super.dispose();
  }

  void _save() {
    final id = youtubeIdFrom(_link.text);
    final title = _title.text.trim();
    setState(() {
      _error = title.isEmpty
          ? 'Please give the video a name'
          : id == null
          ? 'Paste a YouTube link, e.g. https://youtu.be/…'
          : null;
    });
    if (_error != null) return;
    AppScope.of(context).addVideo(VideoLink(title: title, youtubeId: id!));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      20,
      20,
      20,
      20 + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Add a video', style: K.serifStyle(26)),
        const SizedBox(height: 4),
        const Text(
          'Copy the link from YouTube (Share → Copy link) and paste it here.',
          style: TextStyle(color: K.muted),
        ),
        const SizedBox(height: 14),
        TextField(
          key: const Key('videoTitle'),
          controller: _title,
          decoration: const InputDecoration(
            hintText: 'Name, e.g. PVC pipe joint',
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          key: const Key('videoLink'),
          controller: _link,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(hintText: 'YouTube link'),
        ),
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(_error!, style: const TextStyle(color: Colors.red)),
        ],
        const SizedBox(height: 16),
        InkButton(
          key: const Key('saveVideo'),
          label: 'Save video',
          onPressed: _save,
        ),
      ],
    ),
  );
}
