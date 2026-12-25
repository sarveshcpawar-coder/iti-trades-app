import 'package:material_ui/material_ui.dart' hide Text;

import '../../l10n/tr.dart';
import '../../models/content.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import '../../widgets/layout.dart';
import '../mock_test/tests_screen.dart';
import 'trainee_common.dart';

const _tints = [K.mint, K.sun, K.sky, K.pink, K.lilac, K.lime];

/// All videos of the trainee's trade, one folder per syllabus module.
class TraineeVideosTab extends StatefulWidget {
  const TraineeVideosTab({super.key});

  @override
  State<TraineeVideosTab> createState() => _TraineeVideosTabState();
}

class _TraineeVideosTabState extends State<TraineeVideosTab> {
  bool _unfinished = false;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final folders = videoFolders(traineeVideos(app));
    int done(List<ContentItem> f) =>
        f.where((v) => app.isWatched(videoId(v))).length;
    final shown = [
      for (final (i, f) in folders.indexed)
        if (!_unfinished || done(f.$2) < f.$2.length) (i, f.$1, f.$2),
    ];
    return ListView(
      padding: const EdgeInsets.only(bottom: 120),
      children: [
        TabHeader(
          kicker: traineeKicker(app),
          title: 'Videos',
          trailing: const TraineePrice(),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  InkChip(
                    'All modules',
                    on: !_unfinished,
                    onTap: () => setState(() => _unfinished = false),
                  ),
                  InkChip(
                    'Not finished',
                    key: const Key('unfinished'),
                    on: _unfinished,
                    onTap: () => setState(() => _unfinished = true),
                  ),
                  const YearSwitch(),
                ],
              ),
              const SizedBox(height: 14),
              if (folders.isEmpty)
                EmptyState(
                  art: traineeTrade(app).art,
                  title: 'Videos are coming',
                  text: 'Videos for this trade are being added.',
                )
              else if (shown.isEmpty)
                EmptyState(
                  art: traineeTrade(app).art,
                  title: 'All finished!',
                  text: 'You have watched every video here.',
                ),
              CardColumns(
                children: [
                  for (final (i, name, items) in shown)
                    LineCard(
                      key: Key('videos_$name'),
                      leading: ModuleIcon(
                        Icons.folder_outlined,
                        color: _tints[i % _tints.length],
                        size: 44,
                      ),
                      title: name,
                      sub:
                          '${items.length} '
                          '${items.length == 1 ? 'video' : 'videos'}'
                          '${done(items) == items.length
                              ? ' · finished'
                              : done(items) > 0
                              ? ' · ${done(items)} finished'
                              : ''}',
                      percent: folderPercent(app, items),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              VideoFolderScreen(name: name, items: items),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Average watched percent of a folder's videos.
int folderPercent(AppState app, List<ContentItem> items) => items.isEmpty
    ? 0
    : items.fold(0, (s, v) => s + app.watchedPercent(videoId(v))) ~/
          items.length;

/// One module: its next video on top, then every video and the tests.
class VideoFolderScreen extends StatelessWidget {
  const VideoFolderScreen({super.key, required this.name, required this.items});
  final String name;
  final List<ContentItem> items;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final m = RegExp(r'^([\d.]+)\s+(.*)$').firstMatch(name);
    final next = items.firstWhere(
      (v) => !app.isWatched(videoId(v)),
      orElse: () => items.first,
    );
    final at = app.positionOf(videoId(next));
    return Scaffold(
      backgroundColor: K.cream,
      body: SafeArea(
        child: MaxWidth(
          width: 760,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
            children: [
              Row(
                children: [
                  SquareButton(
                    icon: Icons.arrow_back,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (m != null)
                          Text(
                            'Module ${m[1]}',
                            style: const TextStyle(color: K.muted),
                          ),
                        Text(m?[2] ?? name, style: K.serifStyle(23)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              InkBox(
                key: const Key('nextVideo'),
                color: K.ink,
                onTap: () => openVideo(context, next),
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  height: 170,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Expanded(child: Center(child: PlayDot(size: 64))),
                      Text(
                        next.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (at > 5)
                        Text(
                          'Continue from ${at ~/ 60}:'
                          '${(at % 60).toString().padLeft(2, '0')}',
                          style: const TextStyle(color: K.sun, fontSize: 13),
                        ),
                      const SizedBox(height: 8),
                      InkBar(
                        app.watchedPercent(videoId(next)),
                        color: K.saffron,
                        outline: Colors.white,
                        track: Colors.transparent,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text('IN THIS FOLDER', style: K.label),
              const SizedBox(height: 8),
              for (final v in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: LineCard(
                    key: Key('video_${videoId(v)}'),
                    leading: const ModuleIcon(
                      Icons.play_arrow_rounded,
                      color: K.pink,
                      size: 44,
                    ),
                    title: v.title,
                    sub: v.subtitle,
                    percent: app.watchedPercent(videoId(v)),
                    trailing: app.isWatched(videoId(v))
                        ? const DoneTick()
                        : null,
                    onTap: () => openVideo(context, v),
                  ),
                ),
              LineCard(
                leading: const ModuleIcon(
                  Icons.quiz_outlined,
                  color: K.sky,
                  size: 44,
                ),
                title: 'Mock tests',
                sub: 'Test yourself after the videos',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        TestsScreen(tradeIds: [traineeTrade(app).id]),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
