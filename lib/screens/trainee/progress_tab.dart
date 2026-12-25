import 'package:material_ui/material_ui.dart' hide Text;

import '../../l10n/tr.dart';
import '../../models/content.dart';
import '../../models/labs.dart';
import '../../models/mock_test.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import '../mock_test/tests_screen.dart';
import 'trainee_common.dart';

/// A chapter is weak below this best score.
const weakBelow = 60;

/// Best score of each test the trainee has tried, chapter tests first.
List<(MockTest, int)> triedTests(AppState app) {
  final bank = questionBanks[traineeTrade(app).id];
  if (bank == null) return const [];
  return [
    for (final t in bank.allTests(traineeYear(app)))
      if (app.bestScores[t.id] != null) (t, app.bestScores[t.id]!),
  ];
}

/// Average best score of each chapter's tried sets, theory and PYQ together.
Map<String, int> chapterScores(List<(MockTest, int)> tried) {
  final all = <String, List<int>>{};
  for (final (t, p) in tried) {
    if (t.full) continue;
    final name = t.title.replaceFirst(RegExp(r' · Set \d+$'), '');
    all.putIfAbsent(name, () => []).add(p);
  }
  return {
    for (final e in all.entries)
      e.key: (e.value.reduce((a, b) => a + b) / e.value.length).round(),
  };
}

/// The video whose name or folder shares the most words with [chapter].
ContentItem? videoAbout(String chapter, List<ContentItem> videos) {
  Set<String> words(String s) => s
      .toLowerCase()
      .split(RegExp(r'[^a-z]+'))
      .where((w) => w.length > 3)
      .toSet();
  final want = words(chapter);
  ContentItem? best;
  var score = 0;
  for (final v in videos) {
    final n = words('${v.title} ${v.folder}').intersection(want).length;
    if (n > score) {
      best = v;
      score = n;
    }
  }
  return best;
}

class TraineeProgressTab extends StatelessWidget {
  const TraineeProgressTab({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final trade = traineeTrade(app);
    final videos = traineeVideos(app);
    final mine = labsFor(trade.id);
    final labTasks = mine.fold(0, (n, l) => n + l.tasks.length);
    final labDone = mine.fold(0, (n, l) => n + app.labTasksDone(l));
    final tried = triedTests(app);
    final chapters = chapterScores(tried);
    // The best of Full Test 1, 2, 3 and the random test.
    final full = tried
        .where((t) => t.$1.full)
        .fold<int?>(null, (m, t) => m == null || t.$2 > m ? t.$2 : m);
    final weak = chapters.entries.where((c) => c.value < weakBelow).toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    void openTests() => Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TestsScreen(tradeIds: [trade.id]),
      ),
    );
    Widget stat(Color c, String big, String small) => Expanded(
      child: InkBox(
        color: c,
        radius: 18,
        shadow: 3,
        padding: const EdgeInsets.fromLTRB(11, 11, 6, 11),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(big, style: K.serifStyle(24)),
            const SizedBox(height: 2),
            Text(
              small,
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.2,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
    final average = tried.isEmpty
        ? null
        : (tried.fold(0, (s, t) => s + t.$2) / tried.length).round();
    return ListView(
      padding: const EdgeInsets.only(bottom: 120),
      children: [
        TabHeader(
          kicker: traineeKicker(app),
          title: 'My progress',
          trailing: const YearSwitch(),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  stat(
                    K.sky,
                    average == null ? '–' : '$average%',
                    'Average\ntest score',
                  ),
                  const SizedBox(width: 10),
                  stat(
                    K.pink,
                    '${videos.where((v) => app.isWatched(videoId(v))).length}'
                        '/${videos.length}',
                    'Videos\nfinished',
                  ),
                  const SizedBox(width: 10),
                  stat(K.lime, '$labDone/$labTasks', 'Lab tasks\ndone'),
                ],
              ),
              const SizedBox(height: 14),
              InkBox(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Score by chapter',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    if (chapters.isEmpty) ...[
                      const SizedBox(height: 6),
                      const Text(
                        'Take a chapter test and your score shows here.',
                        style: TextStyle(color: K.muted),
                      ),
                      const SizedBox(height: 12),
                      InkChip(
                        'Take a test',
                        key: const Key('takeTest'),
                        color: K.sun,
                        onTap: openTests,
                      ),
                    ],
                    for (final MapEntry(key: name, value: p)
                        in chapters.entries)
                      Padding(
                        padding: const EdgeInsets.only(top: 11),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 5,
                              child: Text(
                                name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              flex: 6,
                              child: InkBar(
                                p,
                                color: p >= 75
                                    ? K.mint
                                    : p >= weakBelow
                                    ? K.sun
                                    : K.pink,
                              ),
                            ),
                            SizedBox(
                              width: 48,
                              child: Text(
                                '$p%',
                                textAlign: TextAlign.right,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              if (weak.isNotEmpty) ...[
                const SizedBox(height: 14),
                _WeakCard(
                  chapter: weak.first.key,
                  score: weak.first.value,
                  video: videoAbout(weak.first.key, videos),
                  onTest: openTests,
                ),
              ],
              const SizedBox(height: 14),
              LineCard(
                leading: const ModuleIcon(
                  Icons.timer_outlined,
                  color: K.sky,
                  size: 44,
                ),
                title: 'Full mock test',
                sub: full == null ? 'Not tried yet' : 'Best score $full%',
                onTap: openTests,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _WeakCard extends StatelessWidget {
  const _WeakCard({
    required this.chapter,
    required this.score,
    required this.video,
    required this.onTest,
  });
  final String chapter;
  final int score;
  final ContentItem? video;
  final VoidCallback onTest;

  @override
  Widget build(BuildContext context) {
    Widget todo(IconData i, String text, VoidCallback onTap) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: InkBox(
        radius: 13,
        shadow: 0,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        onTap: onTap,
        child: Row(
          children: [
            Icon(i, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
    return InkBox(
      key: const Key('weakChapter'),
      color: const Color(0xFFFFF0F6),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Weak chapter',
            style: TextStyle(color: K.muted, fontWeight: FontWeight.w700),
          ),
          Text(chapter, style: K.serifStyle(23)),
          const SizedBox(height: 4),
          Text(
            'Your score is $score%. Do this next:',
            style: const TextStyle(color: K.muted),
          ),
          if (video case final v?)
            todo(
              Icons.play_arrow_rounded,
              'Watch ${v.title}',
              () => openVideo(context, v),
            ),
          todo(Icons.quiz_outlined, 'Take the test again', onTest),
        ],
      ),
    );
  }
}
