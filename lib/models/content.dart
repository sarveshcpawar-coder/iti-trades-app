import 'catalog.dart';
import 'labs.dart';
import 'mock_test.dart';
import 'video_manifest.dart';

/// One piece of teaching content: an interactive HTML page or a printable
/// PDF, both kept online.
class ContentItem {
  const ContentItem({
    required this.title,
    required this.asset,
    required this.years,
    this.subtitle = '',
    this.count = 1,
    this.chapters = '',
    this.folder = '',
  });

  /// The syllabus module this belongs to, e.g. "1.1 Trade introduction".
  /// Items with a folder are grouped into that folder in the app.
  final String folder;

  final String title;
  final String subtitle;

  /// The file: a page of online/ (`page:plumber`) or, for a PDF, its path in
  /// Firestore (`docs/...`).
  final String asset;

  /// Course years this item belongs to.
  final Set<int> years;

  /// How many plans, papers or lab jobs the item holds, for the library.
  final int count;

  /// For a video: its timestamps, one per line ("2:15 Cutting the pipe").
  final String chapters;

  bool get isPdf => asset.endsWith('.pdf');

  /// Mock tests of a trade, written as asset `tests:<trade>`.
  bool get isTests => asset.startsWith('tests:');
  String get testsTrade => asset.substring('tests:'.length);

  /// Videos are written as asset `youtube:<id>`.
  bool get isVideo => asset.startsWith('youtube:');
  String get youtubeId => asset.substring('youtube:'.length);

  /// Bunny Stream videos come from videos.json as asset `bunny:<id>`.
  bool get isBunny => asset.startsWith('bunny:');
  String get bunnyId => asset.substring('bunny:'.length);
}

/// The lesson plans, demo plans and split-up of a trade, one PDF of each per
/// course year. [lessons] and [demos] give the number of plans in each year.
Map<ModuleKind, List<ContentItem>> _plans(
  String file, {
  required List<int> lessons,
  required List<int> demos,
}) {
  final multi = lessons.length > 1;
  List<ContentItem> items(
    String kind,
    String Function(int y) title,
    String Function(int y) subtitle, [
    List<int>? counts,
  ]) => [
    for (var y = 1; y <= lessons.length; y++)
      ContentItem(
        title: title(y) + (multi ? ' · ${y == 1 ? '1st' : '2nd'} year' : ''),
        subtitle: subtitle(y),
        asset: 'docs/${file}_Y${y}_$kind.pdf',
        years: {y},
        count: counts?[y - 1] ?? 1,
      ),
  ];
  return {
    ModuleKind.lessonPlans: items(
      'Lesson_Plans',
      (y) => 'पाठ नियोजन 1–${lessons[y - 1]}',
      (y) => 'Lesson plans · ${lessons[y - 1]} plans',
      lessons,
    ),
    ModuleKind.demoPlans: items(
      'Demo_Plans',
      (y) => 'प्रात्यक्षिक नियोजन 1–${demos[y - 1]}',
      (y) => 'Demo plans · ${demos[y - 1]} plans',
      demos,
    ),
    ModuleKind.splitUp: items(
      'Split_Up',
      (_) => 'Split-up · 48 weeks',
      (_) => 'Day-wise practical and theory',
    ),
  };
}

/// The lab with this [id], as teaching content.
ContentItem _lab(String id, {required Set<int> years}) {
  final l = labs.firstWhere((l) => l.id == id);
  return ContentItem(
    title: l.title,
    subtitle: '${l.about} · ${l.tasks.length} tasks',
    asset: l.asset,
    years: years,
    count: l.tasks.length,
  );
}

/// What content exists for each trade and module. Videos go under
/// ModuleKind.videos as `ContentItem(asset: 'youtube:<id>', chapters: ...)`. A module with no entry
/// is sold as "coming soon" and cannot be bought yet.
final contentLibrary = <String, Map<ModuleKind, List<ContentItem>>>{
  'plumber': {
    ModuleKind.interactive: [
      ContentItem(
        title: 'प्लंबर अभ्यास वर्ग',
        subtitle: 'Plumber class · all trade theory topics',
        asset: 'page:plumber',
        years: {1},
      ),
    ],
    ModuleKind.lessonPlans: [
      ContentItem(
        title: 'पाठ नियोजन 1–81',
        subtitle: 'Lesson plans · 86 plans · 178 pages',
        asset: 'docs/Plumber_Lesson_Plans.pdf',
        years: {1},
        count: 86,
      ),
    ],
    ModuleKind.demoPlans: [
      ContentItem(
        title: 'प्रात्यक्षिक नियोजन 1–60',
        subtitle: 'Demo plans · 60 plans · 125 pages',
        asset: 'docs/Plumber_Demo_Plans.pdf',
        years: {1},
        count: 60,
      ),
    ],
    ModuleKind.splitUp: [
      ContentItem(
        title: 'Split-up · 48 weeks',
        subtitle: 'Day-wise practical and theory · 19 pages',
        asset: 'docs/Plumber_Split_Up.pdf',
        years: {1},
      ),
    ],
    ModuleKind.digitalLab: [
      ContentItem(
        title: 'Pipe Fitting Lab',
        subtitle: 'Interactive pipe-fitting practicals',
        asset: 'page:plumber_lab',
        years: {1},
      ),
    ],
  },
  'fitter': {
    ModuleKind.interactive: const [
      ContentItem(
        title: 'फिटर अभ्यास वर्ग',
        subtitle: 'Fitter class · all topics, year 1 and 2',
        asset: 'page:fitter',
        years: {1, 2},
      ),
    ],
    ..._plans('Fitter', lessons: [63, 65], demos: [72, 70]),
    ModuleKind.digitalLab: [
      _lab('measuring', years: {1, 2}),
    ],
  },
  'electrician': {
    ModuleKind.interactive: const [
      ContentItem(
        title: 'इलेक्ट्रिशियन अभ्यास वर्ग',
        subtitle: 'Electrician class · all topics, year 1 and 2',
        asset: 'page:electrician',
        years: {1, 2},
      ),
    ],
    ..._plans('Electrician', lessons: [66, 68], demos: [72, 79]),
    ModuleKind.digitalLab: [
      _lab('electrical', years: {1, 2}),
    ],
  },
  'wireman': {
    ModuleKind.interactive: const [
      ContentItem(
        title: 'वायरमन अभ्यास वर्ग',
        subtitle: 'Wireman class · all topics, year 1 and 2',
        asset: 'page:wireman',
        years: {1, 2},
      ),
    ],
    ..._plans('Wireman', lessons: [60, 64], demos: [81, 77]),
    ModuleKind.digitalLab: [
      _lab('electrical', years: {1, 2}),
    ],
    ModuleKind.mockPapers: const [
      ContentItem(
        title: 'PYQ notes 2024–26 · 1st year',
        subtitle: '662 solved questions with reasons · 97 pages',
        asset: 'docs/Wireman_Y1_PYQ_Notes.pdf',
        years: {1},
      ),
      ContentItem(
        title: 'PYQ notes 2024–26 · 2nd year',
        subtitle: '732 solved questions with reasons · 108 pages',
        asset: 'docs/Wireman_Y2_PYQ_Notes.pdf',
        years: {2},
      ),
    ],
  },
  'welder': {
    ModuleKind.interactive: const [
      ContentItem(
        title: 'वेल्डर अभ्यास वर्ग',
        subtitle: 'Welder class · all topics of the syllabus',
        asset: 'page:welder',
        years: {1},
      ),
    ],
    ..._plans('Welder', lessons: [83], demos: [100]),
    ModuleKind.digitalLab: [
      _lab('welding', years: {1}),
    ],
  },
  'copa': {
    ModuleKind.interactive: const [
      ContentItem(
        title: 'COPA अभ्यास वर्ग',
        subtitle: 'COPA class · all topics of the syllabus',
        asset: 'page:copa',
        years: {1},
      ),
    ],
    ..._plans('COPA', lessons: [93], demos: [120]),
  },
  'employability': {
    ModuleKind.interactive: [
      ContentItem(
        title: 'रोजगारक्षमता कौशल्ये वर्ग',
        subtitle: 'Employability class · all topics, year 1 and 2',
        asset: 'page:employability',
        years: {1, 2},
      ),
    ],
  },
};

/// How many questions trade [tradeId] has, and of which years; null if none.
(int, Set<int>)? testInfo(String tradeId) => switch (questionBanks[tradeId]) {
  final b? => (b.shown, b.years),
  _ => bankInfo[tradeId],
};

List<ContentItem> contentFor(String tradeId, ModuleKind module, int year) => [
  ...?contentLibrary[tradeId]?[module],
  if (module == ModuleKind.videos) ...?manifestVideos[tradeId],
  // Videos for every trade, such as safety.
  if (module == ModuleKind.videos) ...?manifestVideos['all'],
  if (module == ModuleKind.mockPapers)
    if (testInfo(tradeId) case (final shown, final years))
      ContentItem(
        title: 'Full tests, subject tests and old papers',
        subtitle:
            '$shown questions · '
            'module-wise and full paper',
        asset: 'tests:$tradeId',
        years: years,
        count: shown,
      ),
].where((c) => c.years.contains(year)).toList();

/// True if the module has content for at least one year of [scope].
bool hasContent(String tradeId, ModuleKind module, YearScope scope) =>
    scope.years.any((y) => contentFor(tradeId, module, y).isNotEmpty);

/// True if any module of the trade has content in [scope].
bool tradeHasContent(String tradeId, YearScope scope) =>
    ModuleKind.values.any((m) => hasContent(tradeId, m, scope));
