import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

/// The most questions one set may hold. A bigger module is shared into equal
/// sets, so every question gets a place and no set is left with a few.
const kSetSize = 50;

/// Questions of the CBT paper by subject (DGT AITT pattern: 75 questions,
/// 2 hours): trade theory, workshop calculation, drawing, employability.
const kPaperPattern = {'TT': 38, 'WCS': 6, 'ED': 6, 'ES': 25};
const kPaperMinutes = 120;

/// How many fixed full papers a year has at most: Full Test 1, 2 and 3.
const kFullPapers = 3;

/// The subjects of the CBT paper.
const kSubjects = {
  'TT': 'Trade theory',
  'WCS': 'Workshop calculation',
  'ED': 'Engineering drawing',
  'ES': 'Employability skills',
};

/// Which language the question shows in, as in the DGT CBT's language box.
enum QLang { both, marathi, english }

/// Paper for trades that have only the theory bank.
const kTheoryQuestions = 50;
const kTheoryMinutes = 60;

/// Which section a question or test belongs to.
enum TestKind {
  /// Module-wise trade theory: score at the end, no explanations.
  nimi('Trade theory'),

  /// Previous year questions: years shown, explanation after each question.
  pyq('PYQ'),

  /// One subject of the CBT paper: score at the end, with explanations.
  subject('Subject test'),

  /// A full paper on the CBT pattern.
  full('Full test'),

  /// Questions the person got wrong before.
  practice('Practice');

  const TestKind(this.title);
  final String title;
}

/// One multiple-choice question, from the theory bank or a past exam.
class Question {
  const Question({
    required this.id,
    required this.chapter,
    required this.year,
    required this.q,
    required this.options,
    required this.answer,
    this.qMr = '',
    this.optionsMr = const [],
    this.explain = '',
    this.explainMr = '',
    this.image = '',
    this.video = '',
    this.videoAt = 0,
    this.source = '',
    this.kind = TestKind.nimi,
    this.sem = 0,
    this.code = '',
    this.chapterMr = '',
    this.section = 'TT',
    this.asked = const [],
    this.old = false,
    this.moduleId = '',
    this.optionImages = const [],
  });

  final String id;
  final String chapter;
  final int year;
  final String q;
  final String qMr;
  final List<String> options;
  final List<String> optionsMr;

  /// Index of the right option, 0 for A.
  final int answer;
  final String explain;
  final String explainMr;

  /// Optional picture (diagram): a file name in assets/tests/img, without
  /// .png. See [questionPicture].
  final String image;

  /// Pictures for options that are drawings or formulas; '' where the option
  /// is plain text. Empty when no option has one.
  final List<String> optionImages;

  /// Optional Bunny video id that explains the answer, and the second to
  /// start at.
  final String video;
  final int videoAt;

  /// Where the question came from, like "CBT 2023".
  final String source;

  final TestKind kind;

  /// Semester of a theory module, 0 where the bank has none.
  final int sem;

  /// Short module label, like "M2" or "7".
  final String code;
  final String chapterMr;

  /// Subject of the CBT paper: TT, WCS, ED or ES.
  final String section;

  /// Exam years in which a PYQ was asked.
  final List<int> asked;

  /// True for a topic no longer in the syllabus. A PYQ stays readable but out
  /// of the full test; a theory question is not shown at all ([hidden]).
  final bool old;

  /// Fixed id of the theory module's tests, like "y2-nimi-m5", so that saved
  /// scores stay with a module that moved. Empty: the place in the file.
  final String moduleId;

  /// Kept in the file but shown nowhere.
  bool get hidden => old && kind == TestKind.nimi;

  String optionImage(int i) => i < optionImages.length ? optionImages[i] : '';

  /// True if option [i] is right. Two options printed with the same text
  /// both count, as nobody can tell them apart.
  bool isRight(int i) =>
      i == answer ||
      (i >= 0 &&
          i < options.length &&
          optionImage(i).isEmpty &&
          optionImage(answer).isEmpty &&
          options[i] == options[answer]);

  String optionMr(int i) => i < optionsMr.length ? optionsMr[i] : '';

  static Question? fromJson(Object? j, int fallbackYear) {
    if (j is! Map) return null;
    final id = j['id'], q = j['q'], opts = j['options'], ans = j['answer'];
    if (id is! String || q is! String || opts is! List || ans is! int) {
      return null;
    }
    final options = opts.whereType<String>().toList();
    if (options.length < 2 || ans < 0 || ans >= options.length) return null;
    String s(String k) => j[k] is String ? (j[k] as String).trim() : '';
    final mr = j['options_mr'];
    return Question(
      id: id,
      chapter: s('chapter').isEmpty ? 'General' : s('chapter'),
      year: j['year'] is int ? j['year'] as int : fallbackYear,
      q: q.trim(),
      qMr: s('q_mr'),
      options: options,
      optionsMr: mr is List ? mr.whereType<String>().toList() : const [],
      answer: ans,
      explain: s('explain'),
      explainMr: s('explain_mr'),
      image: s('image'),
      optionImages: j['option_images'] is List
          ? (j['option_images'] as List).whereType<String>().toList()
          : const [],
      kind: s('kind') == 'pyq' ? TestKind.pyq : TestKind.nimi,
      sem: j['sem'] is int ? j['sem'] as int : 0,
      code: s('code'),
      chapterMr: s('chapter_mr'),
      section: s('section').isEmpty ? 'TT' : s('section'),
      asked: j['asked'] is List
          ? (j['asked'] as List).whereType<int>().toList()
          : const [],
      old: j['old'] == true,
      moduleId: s('module_id'),
      video: s('video'),
      videoAt: parseTime(j['video_at']),
      source: s('source'),
    );
  }
}

/// "2:15" or 135 as seconds; 0 if neither.
int parseTime(Object? v) {
  if (v is int) return max(0, v);
  if (v is! String) return 0;
  var s = 0;
  for (final p in v.trim().split(':')) {
    final n = int.tryParse(p);
    if (n == null) return 0;
    s = s * 60 + n;
  }
  return s;
}

String examClock(int seconds) {
  final s = max(0, seconds);
  final h = s ~/ 3600, m = (s % 3600) ~/ 60, r = s % 60;
  String two(int n) => n.toString().padLeft(2, '0');
  return h > 0 ? '$h:${two(m)}:${two(r)}' : '${two(m)}:${two(r)}';
}

/// A test the trainee can start: one set of a module, or a full paper.
class MockTest {
  const MockTest({
    required this.id,
    required this.tradeId,
    required this.title,
    required this.year,
    required this.questions,
    required this.minutes,
    required this.kind,
    this.set = 1,
    this.sets = 1,
    this.from = 1,
    this.pattern = const {},
    this.fixed = false,
  });
  final String id;
  final String tradeId;

  /// Readable name, like "Basic Fitting · Set 2".
  final String title;
  final int year;

  /// The questions of the set; for a full paper, the pool it draws from.
  final List<Question> questions;
  final int minutes;
  final TestKind kind;

  /// Set number, how many sets the module has, and the number in the module
  /// of this set's first question.
  final int set, sets, from;

  /// Full paper only: how many questions to draw per subject.
  final Map<String, int> pattern;

  /// Full paper only: always the same [questions].
  final bool fixed;

  bool get full => kind == TestKind.full;
  int get length =>
      full ? pattern.values.fold(0, (a, b) => a + b) : questions.length;
}

/// One module (chapter) of a section.
class TestModule {
  const TestModule({
    required this.kind,
    required this.code,
    required this.title,
    required this.titleMr,
    required this.sem,
    required this.questions,
    required this.sets,
  });
  final TestKind kind;
  final String code, title, titleMr;
  final int sem;
  final List<Question> questions;
  final List<MockTest> sets;
}

/// Shares [n] questions into equal sets of at most [size]: 146 becomes 49,
/// 49 and 48.
List<int> setSizes(int n, [int size = kSetSize]) {
  if (n <= 0) return const [];
  final k = (n / size).ceil();
  return [for (var i = 0; i < k; i++) n ~/ k + (i < n % k ? 1 : 0)];
}

/// One trade's question file.
class QuestionBank {
  QuestionBank({
    required this.tradeId,
    required this.questions,
    this.minutesPerQuestion = 1.2,
    this.pictures = const {},
  });
  final String tradeId;
  final List<Question> questions;

  /// The PNG pictures of the questions as base64 text, by name.
  final Map<String, String> pictures;

  /// Time allowed per question in a set.
  final double minutesPerQuestion;

  /// Reads a question file; null if it is not valid.
  static QuestionBank? parse(String text) {
    try {
      final j = jsonDecode(text);
      if (j is! Map || j['trade'] is! String || j['questions'] is! List) {
        return null;
      }
      final seen = <String>{};
      final qs = <Question>[];
      for (final raw in j['questions'] as List) {
        final q = Question.fromJson(raw, 1);
        if (q != null && seen.add(q.id)) qs.add(q);
      }
      final mpq = j['minutes_per_question'];
      return QuestionBank(
        tradeId: j['trade'] as String,
        questions: qs,
        minutesPerQuestion: mpq is num && mpq > 0 ? mpq.toDouble() : 1.2,
        pictures: j['pictures'] is Map
            ? (j['pictures'] as Map).cast<String, String>()
            : const {},
      );
    } catch (_) {
      return null;
    }
  }

  late final Set<int> years = {for (final q in questions) q.year};

  /// The questions the app shows, without the hidden ones.
  late final int shown = questions.where((q) => !q.hidden).length;

  List<Question> of(TestKind kind, int year) => [
    for (final q in questions)
      if (q.kind == kind && q.year == year && !q.hidden) q,
  ];

  final _modules = <(TestKind, int), List<TestModule>>{};

  /// The modules of a section for [year], in file order.
  List<TestModule> modules(TestKind kind, int year) =>
      _modules.putIfAbsent((kind, year), () {
        final groups = <(int, String), List<Question>>{};
        for (final q in questions) {
          if (q.kind != kind || q.year != year) continue;
          (groups[(q.sem, q.chapter)] ??= []).add(q);
        }
        final out = <TestModule>[];
        // Hidden modules keep their number, so the ids after them stay.
        var place = 0;
        for (final all in groups.values) {
          if (all.first.moduleId.isEmpty) place++;
          final qs = [
            for (final q in all)
              if (!q.hidden) q,
          ];
          if (qs.isEmpty) continue;
          final first = qs.first;
          out.add(
            TestModule(
              kind: kind,
              code: first.code.isEmpty ? '${out.length + 1}' : first.code,
              title: first.chapter,
              titleMr: first.chapterMr,
              sem: first.sem,
              questions: qs,
              sets: _sets(
                qs,
                kind: kind,
                year: year,
                title: first.chapter,
                id: first.moduleId.isEmpty
                    ? '$tradeId-y$year-${kind.name}-m$place'
                    : '$tradeId-${first.moduleId}',
              ),
            ),
          );
        }
        return out;
      });

  /// The full mock test of [year]: the DGT paper pattern where past papers
  /// cover every subject, else a trade theory paper from the theory bank.
  /// It draws new questions each time.
  MockTest? fullTest(int year) {
    final pyq = of(TestKind.pyq, year).where((q) => !q.old).toList();
    final hasAll = kPaperPattern.entries.every(
      (e) => pyq.where((q) => q.section == e.key).length >= e.value,
    );
    final pool = hasAll ? pyq : of(TestKind.nimi, year);
    if (pool.isEmpty) return null;
    final n = min(kTheoryQuestions, pool.length);
    return MockTest(
      id: '$tradeId-y$year-full',
      tradeId: tradeId,
      title: 'Random test',
      year: year,
      questions: pool,
      minutes: hasAll
          ? kPaperMinutes
          : max(1, (kTheoryMinutes * n / kTheoryQuestions).ceil()),
      kind: TestKind.full,
      pattern: hasAll ? kPaperPattern : {'TT': n},
    );
  }

  /// Full Test 1, 2 and 3: the same questions every time, and none of them in
  /// two papers. Fewer when there are not enough questions.
  List<MockTest> fullTests(int year) {
    final any = fullTest(year);
    if (any == null) return const [];
    final by = {
      for (final s in any.pattern.keys)
        s: [
          for (final q in any.questions)
            if (q.section == s) q,
        ],
    };
    final papers = any.pattern.entries.fold(
      kFullPapers,
      (n, e) => min(n, by[e.key]!.length ~/ e.value),
    );
    return [
      for (var t = 0; t < papers; t++)
        MockTest(
          id: '$tradeId-y$year-full${t + 1}',
          tradeId: tradeId,
          title: 'Full Test ${t + 1}',
          year: year,
          // Evenly spread over the file, so that every module gets its share.
          questions: [
            for (final MapEntry(key: s, value: n) in any.pattern.entries)
              for (var i = 0; i < n; i++) by[s]![i * (by[s]!.length ~/ n) + t],
          ],
          minutes: any.minutes,
          kind: TestKind.full,
          pattern: any.pattern,
          fixed: true,
        ),
    ];
  }

  /// Workshop calculation, drawing or employability as one module of sets,
  /// or null without questions. Employability is the same for every trade, so
  /// all trades share it.
  TestModule? subject(String section, int year) {
    final qs = section == 'ES'
        ? sharedEmployability(year)
        : [
            for (final q in of(TestKind.pyq, year))
              if (q.section == section && !q.old) q,
          ];
    if (qs.isEmpty) return null;
    final title = kSubjects[section]!;
    return TestModule(
      kind: TestKind.subject,
      code: section,
      title: title,
      titleMr: '',
      sem: 0,
      questions: qs,
      sets: _sets(
        qs,
        kind: TestKind.subject,
        year: year,
        title: title,
        id: '$tradeId-y$year-subject-$section',
      ),
    );
  }

  List<MockTest> _sets(
    List<Question> qs, {
    required TestKind kind,
    required int year,
    required String title,
    required String id,
  }) {
    final sizes = setSizes(qs.length);
    var at = 0;
    final sets = <MockTest>[];
    for (var i = 0; i < sizes.length; i++) {
      sets.add(
        MockTest(
          id: '$id-s${i + 1}',
          tradeId: tradeId,
          title: sizes.length == 1 ? title : '$title · Set ${i + 1}',
          year: year,
          questions: qs.sublist(at, at + sizes[i]),
          minutes: max(1, (sizes[i] * minutesPerQuestion).ceil()),
          kind: kind,
          set: i + 1,
          sets: sizes.length,
          from: at + 1,
        ),
      );
      at += sizes[i];
    }
    return sets;
  }

  /// Every test of [year], for the progress page.
  List<MockTest> allTests(int year) => [
    ...tests(year),
    ...fullTests(year),
    for (final s in kSubjects.keys)
      if (s != 'TT') ...?subject(s, year)?.sets,
  ];

  /// Every test of [year]: theory sets, PYQ sets, then the random full
  /// test.
  List<MockTest> tests(int year) => [
    for (final k in [TestKind.nimi, TestKind.pyq])
      for (final m in modules(k, year)) ...m.sets,
    ?fullTest(year),
  ];
}

/// The questions to show: a set keeps the file's order; a full paper draws a
/// fresh set each time, subject by subject, unless it is a fixed one.
List<Question> paperFor(MockTest t, [Random? rnd]) {
  if (!t.full || t.fixed) return t.questions;
  final r = rnd ?? Random();
  return [
    for (final e in t.pattern.entries)
      ...(t.questions.where((q) => q.section == e.key).toList()..shuffle(r))
          .take(e.value),
  ];
}

/// Question banks by trade id. A trade's bank is here once it is downloaded.
final Map<String, QuestionBank> questionBanks = {};

/// The employability questions of all trades' past papers, which every trade
/// uses. Null until downloaded.
QuestionBank? employabilityBank;

/// What is known of a trade's bank before it is downloaded: the number of
/// questions and their years.
final Map<String, (int, Set<int>)> bankInfo = {};

final _pictures = <String, Uint8List>{};

/// The PNG picture [name] of a question, or null.
Uint8List? questionPicture(String name) {
  if (_pictures[name] case final p?) return p;
  for (final b in [...questionBanks.values, ?employabilityBank]) {
    if (b.pictures[name] case final text?) {
      return _pictures[name] = base64Decode(text);
    }
  }
  return null;
}

/// The questions of [ids] that belong to [tradeId] and [year], in the order
/// of [ids]. Employability counts for every trade.
List<Question> pickQuestions(Iterable<String> ids, String tradeId, int year) {
  final by = {
    for (final q in sharedEmployability(year)) q.id: q,
    for (final q in questionBanks[tradeId]?.questions ?? const <Question>[])
      if (q.year == year) q.id: q,
  };
  return [for (final id in ids) ?by[id]];
}

/// A test of up to [kSetSize] questions the person got wrong before, or null
/// if there are none.
MockTest? wrongTest(Iterable<String> wrong, String tradeId, int year) {
  final qs = pickQuestions(wrong, tradeId, year).take(kSetSize).toList();
  if (qs.isEmpty) return null;
  return MockTest(
    id: '$tradeId-y$year-wrong',
    tradeId: tradeId,
    title: 'My wrong questions',
    year: year,
    questions: qs,
    minutes: max(1, (qs.length * 1.2).ceil()),
    kind: TestKind.practice,
  );
}

/// Finds the test and the questions of a saved attempt or result. Null when
/// an update of the app changed them.
(MockTest, List<Question>)? _saved(Map j) {
  final id = j['t'] as String, trade = j['trade'] as String;
  final year = j['y'] as int;
  final ids = (j['q'] as List).cast<String>();
  final qs = pickQuestions(ids, trade, year);
  if (qs.isEmpty || qs.length != ids.length) return null;
  final bank =
      questionBanks[trade] ?? QuestionBank(tradeId: trade, questions: const []);
  final test = id.endsWith('-wrong')
      ? wrongTest(ids, trade, year)
      : bank.allTests(year).where((t) => t.id == id).firstOrNull;
  return test == null ? null : (test, qs);
}

Map<String, Object> _toSave(
  MockTest t,
  List<Question> qs,
  List<int?> chosen,
  int seconds,
  QLang lang,
) => {
  't': t.id,
  'title': t.title,
  'trade': t.tradeId,
  'y': t.year,
  'q': [for (final q in qs) q.id],
  'a': [for (final c in chosen) c ?? -1],
  's': seconds,
  'l': lang.name,
};

List<int?> _chosen(Map j) => [
  for (final c in (j['a'] as List).cast<int>()) c < 0 ? null : c,
];

final _shared = <int, (int, List<Question>)>{};

/// The employability questions of [year] from every trade's past papers, each
/// one once.
List<Question> sharedEmployability(int year) {
  if (employabilityBank case final b?) return b.of(TestKind.pyq, year);
  String plain(String s) => s.toLowerCase().replaceAll(RegExp(r'[\W_]+'), '');
  final total = questionBanks.values.fold(0, (n, b) => n + b.questions.length);
  if (_shared[year] case (final n, final qs) when n == total) return qs;
  final seen = <String>{};
  final out = [
    // Sorted, so that the sets do not depend on which file loaded first.
    for (final t in questionBanks.keys.toList()..sort())
      for (final q in questionBanks[t]!.questions)
        if (q.kind == TestKind.pyq &&
            q.section == 'ES' &&
            q.year == year &&
            !q.old &&
            seen.add('${plain(q.q)}|${plain(q.options[q.answer])}'))
          q,
  ];
  _shared[year] = (total, out);
  return out;
}

bool applyQuestionFile(String text) {
  final b = QuestionBank.parse(text);
  if (b == null) return false;
  questionBanks[b.tradeId] = b;
  return true;
}

/// How a question stands in the palette, as in the DGT CBT.
enum QState { notVisited, notAnswered, answered, marked, answeredMarked }

/// A running attempt.
class Attempt {
  Attempt(this.test, this.questions)
    : chosen = List<int?>.filled(questions.length, null),
      visited = List<bool>.filled(questions.length, false),
      marked = List<bool>.filled(questions.length, false) {
    if (questions.isNotEmpty) visited[0] = true;
  }
  final MockTest test;
  final List<Question> questions;
  final List<int?> chosen;
  final List<bool> visited;
  final List<bool> marked;

  /// PYQ sets: questions whose answer has been checked. Their explanation is
  /// open and the choice is fixed.
  late final List<bool> checked = List<bool>.filled(questions.length, false);
  int current = 0;
  int secondsUsed = 0;
  QLang lang = QLang.both;

  Map<String, Object> toJson() {
    List<int> on(List<bool> l) => [
      for (var i = 0; i < l.length; i++)
        if (l[i]) i,
    ];
    return {
      ..._toSave(test, questions, chosen, secondsUsed, lang),
      'v': on(visited),
      'm': on(marked),
      'c': on(checked),
      'i': current,
    };
  }

  /// A test left in the middle, or null if it cannot be continued.
  static Attempt? fromJson(Map j) {
    try {
      final found = _saved(j);
      if (found == null) return null;
      final a = Attempt(found.$1, found.$2)
        ..secondsUsed = j['s'] as int
        ..lang = QLang.values.byName(j['l'] as String);
      a.chosen.setAll(0, _chosen(j));
      for (final (list, key) in [
        (a.visited, 'v'),
        (a.marked, 'm'),
        (a.checked, 'c'),
      ]) {
        for (final i in (j[key] as List).cast<int>()) {
          list[i] = true;
        }
      }
      return a..go(j['i'] as int);
    } catch (_) {
      return null;
    }
  }

  int get answered => chosen.where((c) => c != null).length;

  int get secondsLeft => test.minutes * 60 - secondsUsed;

  void go(int i) {
    current = i.clamp(0, questions.length - 1);
    visited[current] = true;
  }

  QState state(int i) {
    final a = chosen[i] != null;
    if (marked[i]) return a ? QState.answeredMarked : QState.marked;
    if (a) return QState.answered;
    return visited[i] ? QState.notAnswered : QState.notVisited;
  }

  int count(QState s) =>
      List.generate(questions.length, state).where((x) => x == s).length;

  Result finish() =>
      Result(test, questions, List.of(chosen), secondsUsed, lang: lang);
}

class Result {
  Result(
    this.test,
    this.questions,
    this.chosen,
    this.seconds, {
    this.lang = QLang.both,
    DateTime? date,
  }) : date = date ?? DateTime.now();
  final MockTest test;
  final List<Question> questions;
  final List<int?> chosen;
  final int seconds;

  /// The language the test was read in.
  final QLang lang;
  final DateTime date;

  Map<String, Object> toJson() => {
    ..._toSave(test, questions, chosen, seconds, lang),
    'r': right,
    'at': date.toIso8601String(),
  };

  /// A past result with its answers, or null if its questions have changed.
  static Result? fromJson(Map j) {
    try {
      final found = _saved(j);
      if (found == null) return null;
      return Result(
        found.$1,
        found.$2,
        _chosen(j),
        j['s'] as int,
        lang: QLang.values.byName(j['l'] as String),
        date: DateTime.parse(j['at'] as String),
      );
    } catch (_) {
      return null;
    }
  }

  bool isRight(int i) => chosen[i] != null && questions[i].isRight(chosen[i]!);
  int get right =>
      List.generate(questions.length, isRight).where((x) => x).length;
  int get skipped => chosen.where((c) => c == null).length;
  int get wrong => questions.length - right - skipped;
  int get percent =>
      questions.isEmpty ? 0 : (right * 100 / questions.length).round();

  /// Right answers out of questions, per module.
  Map<String, (int, int)> byChapter() => _by((q) => q.chapter);

  /// Right answers out of questions, per subject.
  Map<String, (int, int)> bySubject() =>
      _by((q) => kSubjects[q.section] ?? q.section);

  Map<String, (int, int)> _by(String Function(Question q) key) {
    final m = <String, (int, int)>{};
    for (var i = 0; i < questions.length; i++) {
      final k = key(questions[i]);
      final (r, n) = m[k] ?? (0, 0);
      m[k] = (r + (isRight(i) ? 1 : 0), n + 1);
    }
    return m;
  }
}
