/// Digital labs a trainee can practise in, task by task. The lab itself is a
/// bundled HTML page; it reports each Check back to the app.
library;

import 'dart:convert';

class LabTask {
  const LabTask(this.key, this.title, this.titleMr);

  /// The task's name inside the lab page.
  final String key;
  final String title;
  final String titleMr;
}

class Lab {
  const Lab({
    required this.id,
    required this.tradeId,
    required this.title,
    required this.about,
    required this.asset,
    required this.art,
    required this.tasks,
  });
  final String id;
  final String tradeId;
  final String title;
  final String about;
  final String asset;
  final String art;
  final List<LabTask> tasks;

  /// Where the best score of [t] is kept.
  String scoreKey(LabTask t) => '$id/${t.key}';
}

/// A task passes at this score. One red mistake costs 12 points, so a pass
/// also means no mistakes.
const labPass = 90;

/// 3 stars for a perfect 100, 2 for a pass, 1 for close.
int labStars(int score) => score >= 100
    ? 3
    : score >= labPass
    ? 2
    : score >= 70
    ? 1
    : 0;

enum IssueLevel { mistake, warning, tip }

class LabIssue {
  const LabIssue(this.level, this.text, this.textMr);
  final IssueLevel level;
  final String text;
  final String textMr;
}

/// What the lab found when the trainee pressed Check.
class LabResult {
  const LabResult({
    required this.task,
    required this.score,
    this.issues = const [],
  });
  final String task;
  final int score;
  final List<LabIssue> issues;

  bool get passed => score >= labPass;

  /// Reads the lab page's message; null if it is not one.
  static LabResult? parse(String text) {
    try {
      final j = jsonDecode(text) as Map;
      final task = j['task'], score = j['score'];
      if (task is! String || score is! num) return null;
      return LabResult(
        task: task,
        score: score.toInt().clamp(0, 100),
        issues: [
          for (final i in (j['issues'] ?? const []) as List)
            LabIssue(
              switch (i['sev']) {
                'err' => IssueLevel.mistake,
                'warn' => IssueLevel.warning,
                _ => IssueLevel.tip,
              },
              '${i['en'] ?? ''}',
              '${i['mr'] ?? ''}',
            ),
        ],
      );
    } catch (_) {
      return null;
    }
  }
}

const labs = <Lab>[
  Lab(
    id: 'pipe_fitting',
    tradeId: 'plumber',
    title: 'Pipe Fitting Lab',
    about: 'Join pipes on screen and check for leaks',
    asset: 'assets/content/plumber_lab.html',
    art: 'pipe',
    tasks: [
      LabTask('task1', 'Tank to two taps', 'टाकीपासून दोन नळ'),
      LabTask('task2', 'Geyser line', 'गिझर लाईन'),
      LabTask('task3', 'Bathroom drainage', 'बाथरूम ड्रेनेज'),
      LabTask('task4', 'Reduce the main line', 'मुख्य लाईन कमी करणे'),
      LabTask('task5', 'GI threaded line', 'GI थ्रेडेड लाईन'),
      LabTask('task6', 'PPR hot water', 'PPR गरम पाणी'),
      LabTask('task7', 'Farm line over 6 m', '6 m पेक्षा लांब शेती लाईन'),
      LabTask('task8', '45° offset', '45° ऑफसेट'),
      LabTask('task9', 'Old GI to new CPVC', 'जुना GI ते नवीन CPVC'),
      LabTask('task10', 'Repair the leaks', 'गळती दुरुस्त करा'),
      LabTask('task11', 'Two-floor soil stack', 'दोन मजली सॉईल स्टॅक'),
      LabTask('task12', 'Basin and floor trap', 'बेसिन व नाहणी ट्रॅप'),
      LabTask('task13', 'Kitchen sink', 'किचन सिंक'),
      LabTask('task14', 'Fewest fittings', 'कमीत कमी फिटिंग्ज'),
      LabTask('task15', 'Complete bathroom', 'संपूर्ण बाथरूम'),
    ],
  ),
];

List<Lab> labsFor(String tradeId) => [
  for (final l in labs)
    if (l.tradeId == tradeId) l,
];
