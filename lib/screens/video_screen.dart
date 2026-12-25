import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart' hide Text;
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../l10n/tr.dart';
import '../models/videos.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/bunny_player.dart';
import '../widgets/fullscreen.dart';

/// Plays one video on a dark stage. It starts where it was left last time,
/// lists the video's timestamps (tap to jump, the current one is lit), and
/// lets the instructor add their own timestamp at the current moment.
class VideoScreen extends StatefulWidget {
  const VideoScreen({super.key, required this.video});
  final VideoLink video;

  /// Tests have no web view: they set this to false and get a stand-in.
  static bool usePlayer = true;

  @override
  State<VideoScreen> createState() => _VideoScreenState();
}

class _VideoScreenState extends State<VideoScreen> {
  YoutubePlayerController? _player;
  BunnyController? _bunny;
  StreamSubscription<YoutubeVideoState>? _sub;
  late AppState _app;
  bool _started = false;
  int _pos = 0;
  int _length = 0;
  int _resumedFrom = 0;
  DateTime _lastSave = DateTime.now();

  /// Only the video is on screen.
  bool _full = false;

  /// The browser refused full screen: the video fills the page instead, and
  /// needs its own way out because Esc does nothing.
  bool _pageOnly = false;

  /// Keeps the player running when it moves between the two layouts.
  final _stageKey = GlobalKey();
  late final void Function() _stopWatching;

  @override
  void initState() {
    super.initState();
    _stopWatching = onFullscreenExit(() => _setFull(false));
  }

  Future<void> _setFull(bool on) async {
    if (!mounted || on == _full) return;
    setState(() {
      _full = on;
      _pageOnly = false;
    });
    if (!on) _bunny?.leaveFullscreen?.call();
    // On phones the YouTube player draws its own full screen.
    if (!kIsWeb && _player != null) {
      on ? _player!.enterFullScreen() : _player!.exitFullScreen();
    }
    final ok = await setFullscreen(on, landscape: true);
    if (mounted && _full && !ok) setState(() => _pageOnly = true);
  }

  String get _id => widget.video.youtubeId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _app = AppScope.of(context);
    if (_started) return;
    _started = true;
    _app.lastVideo = _id;
    final from = _app.positionOf(_id);
    _resumedFrom = from > 5 ? from : 0;
    _pos = _resumedFrom;
    if (!VideoScreen.usePlayer) return;
    if (widget.video.bunny) {
      _bunny = BunnyController();
      return;
    }
    final p = YoutubePlayerController.fromVideoId(
      videoId: _id,
      startSeconds: _resumedFrom.toDouble(),
      params: const YoutubePlayerParams(
        showFullscreenButton: true,
        strictRelatedVideos: true,
        playsInline: true,
      ),
    );
    if (!kIsWeb) p.setFullScreenListener(_setFull);
    _player = p;
    _sub = p.videoStateStream.listen(
      (s) => _onPosition(s.position.inSeconds, p.metadata.duration.inSeconds),
    );
  }

  void _onPosition(int secs, int duration) {
    _app.watched(_id, secs, duration);
    if (duration > 0) _length = duration;
    if (secs == _pos) return;
    if (mounted) setState(() => _pos = secs);
    if (DateTime.now().difference(_lastSave).inSeconds >= 5) {
      _lastSave = DateTime.now();
      _app.savePosition(_id, secs);
    }
  }

  @override
  void dispose() {
    _stopWatching();
    if (_full) setFullscreen(false);
    _sub?.cancel();
    _app.savePosition(_id, _pos);
    _player?.close();
    super.dispose();
  }

  void _seek(int seconds) {
    setState(() => _pos = seconds);
    _player?.seekTo(seconds: seconds.toDouble(), allowSeekAhead: true);
    _player?.playVideo();
    _bunny?.seek(seconds);
    _app.savePosition(_id, seconds);
  }

  /// Jumps 10 seconds back or forward. A paused video stays paused.
  void _skip(int by) {
    var to = _pos + by;
    if (_length > 0 && to > _length) to = _length;
    if (to < 0) to = 0;
    setState(() => _pos = to);
    _player?.seekTo(seconds: to.toDouble(), allowSeekAhead: true);
    _bunny?.seek(to, play: false);
    _app.savePosition(_id, to);
  }

  Future<void> _addMark() async {
    final at = _pos;
    final label = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: K.cream,
        title: Text('Timestamp at ${clock(at)}'),
        content: TextField(
          key: const Key('markLabel'),
          controller: label,
          autofocus: true,
          decoration: InputDecoration(
            hintText: tr(context, 'What happens here, e.g. Threading starts'),
          ),
          onSubmitted: (_) => Navigator.of(ctx).pop(true),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('saveMark'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final text = label.text.trim();
    await _app.addMark(
      _id,
      Chapter(at, text.isEmpty ? 'My mark' : text, mine: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final chapters = [
      ...parseChapters(widget.video.chapters),
      ...app.marksOf(_id),
    ]..sort((a, b) => a.seconds.compareTo(b.seconds));
    final now = currentChapter(chapters, _pos);

    final player = Center(
      key: _stageKey,
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: _bunny != null
            ? BunnyPlayer(
                videoId: _id,
                start: _resumedFrom,
                controller: _bunny!,
                onPosition: _onPosition,
                onFullscreen: _setFull,
              )
            : _player != null
            ? YoutubePlayer(
                controller: _player!,
                backgroundColor: K.ink,
                autoFullScreen: false,
              )
            : Container(
                key: const Key('playerStandIn'),
                color: Colors.black,
                alignment: Alignment.center,
                child: Text(
                  clock(_pos),
                  style: const TextStyle(color: Colors.white54),
                ),
              ),
      ),
    );

    // On phones the Bunny player's own corner button does it: it turns into
    // "exit" in full screen, so a second button would only confuse.
    final ownButton = !kIsWeb && _bunny != null;

    // In a browser the video takes every click, so the buttons sit below it.
    final stage = kIsWeb
        ? Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(child: player),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _SkipButton(back: true, onTap: () => _skip(-10)),
                  const SizedBox(width: 28),
                  _SkipButton(back: false, onTap: () => _skip(10)),
                ],
              ),
            ],
          )
        : _SkipOverlay(onSkip: _skip, child: player);

    final panel = _TimestampPanel(
      chapters: chapters,
      current: now,
      position: _pos,
      resumedFrom: _resumedFrom,
      onSeek: _seek,
      onAdd: _addMark,
      onRemove: (c) => app.removeMark(_id, c),
    );

    if (_full) {
      final exit = IconButton(
        key: const Key('exitFullscreen'),
        tooltip: tr(context, 'Exit full screen'),
        style: IconButton.styleFrom(backgroundColor: Colors.black54),
        onPressed: () => _setFull(false),
        icon: const Icon(Icons.fullscreen_exit, color: Colors.white),
      );
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _setFull(false);
        },
        child: Scaffold(
          backgroundColor: Colors.black,
          // A button over the video gets no clicks in a browser, so there it
          // sits above the video. In real full screen Esc is enough.
          body: _pageOnly
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    exit,
                    Expanded(child: stage),
                  ],
                )
              : Stack(
                  children: [
                    Positioned.fill(child: stage),
                    if (!kIsWeb && !ownButton)
                      Positioned(top: 8, right: 8, child: exit),
                  ],
                ),
        ),
      );
    }

    return Scaffold(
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
                      widget.video.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: K.serifStyle(20, color: Colors.white),
                    ),
                  ),
                  if (!ownButton)
                    FullscreenButton(dark: true, onTap: () => _setFull(true)),
                ],
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, c) => c.maxWidth >= 900
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 8, 16),
                              child: stage,
                            ),
                          ),
                          SizedBox(width: 340, child: panel),
                        ],
                      )
                    : Column(
                        children: [
                          stage,
                          Expanded(child: panel),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The 10-second buttons over the video. They fade away after a few seconds
/// and come back when the video is touched.
class _SkipOverlay extends StatefulWidget {
  const _SkipOverlay({required this.onSkip, required this.child});
  final void Function(int by) onSkip;
  final Widget child;

  @override
  State<_SkipOverlay> createState() => _SkipOverlayState();
}

class _SkipOverlayState extends State<_SkipOverlay> {
  bool _shown = true;
  Timer? _hide;

  @override
  void initState() {
    super.initState();
    _hideSoon();
  }

  @override
  void dispose() {
    _hide?.cancel();
    super.dispose();
  }

  void _hideSoon() {
    _hide?.cancel();
    _hide = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _shown = false);
    });
  }

  @override
  Widget build(BuildContext context) => Listener(
    // Only watches: the touch still reaches the player.
    onPointerDown: (_) {
      if (!_shown) setState(() => _shown = true);
      _hideSoon();
    },
    child: Stack(
      alignment: Alignment.center,
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            ignoring: !_shown,
            child: AnimatedOpacity(
              opacity: _shown ? 1 : 0,
              duration: const Duration(milliseconds: 200),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _SkipButton(back: true, onTap: () => widget.onSkip(-10)),
                  // Room for the player's own play button.
                  const SizedBox(width: 72),
                  _SkipButton(back: false, onTap: () => widget.onSkip(10)),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _SkipButton extends StatelessWidget {
  const _SkipButton({required this.back, required this.onTap});
  final bool back;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => IconButton(
    key: Key(back ? 'back10' : 'forward10'),
    tooltip: back ? 'Back 10 seconds' : 'Forward 10 seconds',
    iconSize: 34,
    style: IconButton.styleFrom(backgroundColor: Colors.black54),
    onPressed: onTap,
    icon: Icon(
      back ? Icons.replay_10_rounded : Icons.forward_10_rounded,
      color: Colors.white,
    ),
  );
}

class _TimestampPanel extends StatelessWidget {
  const _TimestampPanel({
    required this.chapters,
    required this.current,
    required this.position,
    required this.resumedFrom,
    required this.onSeek,
    required this.onAdd,
    required this.onRemove,
  });

  final List<Chapter> chapters;
  final int current;
  final int position;
  final int resumedFrom;
  final void Function(int seconds) onSeek;
  final VoidCallback onAdd;
  final void Function(Chapter c) onRemove;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
    children: [
      if (resumedFrom > 0)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              const Icon(Icons.history, color: K.sun, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Continuing from ${clock(resumedFrom)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              TextButton(
                key: const Key('startOver'),
                onPressed: () => onSeek(0),
                child: const Text('Start over', style: TextStyle(color: K.sun)),
              ),
            ],
          ),
        ),
      Row(
        children: [
          const Expanded(
            child: Text(
              'TIMESTAMPS',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
                letterSpacing: 1.4,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          TextButton.icon(
            key: const Key('addMark'),
            onPressed: onAdd,
            icon: const Icon(Icons.bookmark_add_outlined, color: K.sun),
            label: Text(
              'Mark ${clock(position)}',
              style: const TextStyle(color: K.sun),
            ),
          ),
        ],
      ),
      if (chapters.isEmpty)
        const Padding(
          padding: EdgeInsets.only(top: 6),
          child: Text(
            'No timestamps yet. Tap "Mark" while the video plays to save '
            'the moment, so you can jump back to it in class.',
            style: TextStyle(color: Colors.white60),
          ),
        ),
      for (var i = 0; i < chapters.length; i++)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Material(
            color: i == current ? K.sun : Colors.white10,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              key: Key('chapter_${chapters[i].seconds}'),
              borderRadius: BorderRadius.circular(12),
              onTap: () => onSeek(chapters[i].seconds),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
                child: Row(
                  children: [
                    Text(
                      clock(chapters[i].seconds),
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                        color: i == current ? K.ink : K.sun,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        chapters[i].label,
                        style: TextStyle(
                          color: i == current ? K.ink : Colors.white,
                          fontWeight: i == current
                              ? FontWeight.w800
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                    if (chapters[i].mine)
                      IconButton(
                        tooltip: tr(context, 'Remove'),
                        visualDensity: VisualDensity.compact,
                        onPressed: () => onRemove(chapters[i]),
                        icon: Icon(
                          Icons.close,
                          size: 18,
                          color: i == current ? K.ink : Colors.white54,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

/// Full screen toggle, for showing lessons and videos on a projector.
class FullscreenButton extends StatefulWidget {
  const FullscreenButton({super.key, this.dark = false, this.onTap});
  final bool dark;

  /// What to do instead of only hiding the phone's bars.
  final VoidCallback? onTap;

  @override
  State<FullscreenButton> createState() => _FullscreenButtonState();
}

class _FullscreenButtonState extends State<FullscreenButton> {
  @override
  void dispose() {
    // Going back from a lesson ends its full screen. A browser keeps it, for
    // the projector.
    if (!kIsWeb && widget.onTap == null) setFullscreen(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 8),
    child: InkChip(
      'Full screen',
      key: const Key('fullscreen'),
      color: widget.dark ? K.sun : K.paper,
      onTap: widget.onTap ?? toggleFullscreen,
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
  final _chapters = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _link.dispose();
    _chapters.dispose();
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
    AppScope.of(context).addVideo(
      VideoLink(title: title, youtubeId: id!, chapters: _chapters.text.trim()),
    );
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
          decoration: InputDecoration(
            hintText: tr(context, 'Name, e.g. PVC pipe joint'),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          key: const Key('videoLink'),
          controller: _link,
          keyboardType: TextInputType.url,
          decoration: InputDecoration(hintText: tr(context, 'YouTube link')),
        ),
        const SizedBox(height: 10),
        TextField(
          key: const Key('videoChapters'),
          controller: _chapters,
          minLines: 2,
          maxLines: 5,
          decoration: InputDecoration(
            hintText: tr(
              context,
              'Timestamps (optional), one per line:\n0:00 Tools\n2:15 Cutting the pipe',
            ),
          ),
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
