import 'dart:convert';
import 'dart:math';

/// The most questions one set may hold. A bigger module is shared into equal
/// sets, so every question gets a place and no set is left with a few.
const kSetSize = 50;

/// Questions of the CBT paper by subject (DGT AITT pattern: 75 questions,
/// 2 hours): trade theory, workshop calculation, drawing, employability.
const kPaperPattern = {'TT': 38, 'WCS': 6, 'ED': 6, 'ES': 25};
const kPaperMinutes = 120;

/// Paper for trades that have only the NIMI bank (trade theory).
const kTheoryQuestions = 50;
const kTheoryMinutes = 60;

/// Which section a question or test belongs to.
enum TestKind {
  /// Module-wise NIMI questions: score at the end, no explanations.
  nimi('NIMI Mock Test'),

  /// Previous year questions: years shown, explanation after each question.
  pyq('PYQ'),

  /// A full paper on the CBT pattern.
  full('Full mock test');

  const TestKind(this.title);
  final String title;
}

/// One multiple-choice question, from the NIMI bank or a past exam.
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
  /// .png.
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

  /// Semester of a NIMI module, 0 where the bank has none.
  final int sem;

  /// Short module label, like "M2" or "7".
  final String code;
  final String chapterMr;

  /// Subject of the CBT paper: TT, WCS, ED or ES.
  final String section;

  /// Exam years in which a PYQ was asked.
  final List<int> asked;

  /// True for a PYQ on a topic no longer in the syllabus.
  final bool old;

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
  });
  final String tradeId;
  final List<Question> questions;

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
      );
    } catch (_) {
      return null;
    }
  }

  late final Set<int> years = {for (final q in questions) q.year};

  List<Question> of(TestKind kind, int year) => [
    for (final q in questions)
      if (q.kind == kind && q.year == year) q,
  ];

  final _modules = <(TestKind, int), List<TestModule>>{};

  /// The modules of a section for [year], in file order.
  List<TestModule> modules(TestKind kind, int year) =>
      _modules.putIfAbsent((kind, year), () {
        final groups = <(int, String), List<Question>>{};
        for (final q in of(kind, year)) {
          (groups[(q.sem, q.chapter)] ??= []).add(q);
        }
        final out = <TestModule>[];
        for (final qs in groups.values) {
          final first = qs.first;
          final sizes = setSizes(qs.length);
          var at = 0;
          final sets = <MockTest>[];
          for (var i = 0; i < sizes.length; i++) {
            sets.add(
              MockTest(
                id: '$tradeId-y$year-${kind.name}-m${out.length + 1}-s${i + 1}',
                tradeId: tradeId,
                title: sizes.length == 1
                    ? first.chapter
                    : '${first.chapter} · Set ${i + 1}',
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
          out.add(
            TestModule(
              kind: kind,
              code: first.code.isEmpty ? '${out.length + 1}' : first.code,
              title: first.chapter,
              titleMr: first.chapterMr,
              sem: first.sem,
              questions: qs,
              sets: sets,
            ),
          );
        }
        return out;
      });

  /// The full mock test of [year]: the DGT paper pattern where past papers
  /// cover every subject, else a trade theory paper from the NIMI bank.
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
      title: TestKind.full.title,
      year: year,
      questions: pool,
      minutes: hasAll
          ? kPaperMinutes
          : max(1, (kTheoryMinutes * n / kTheoryQuestions).ceil()),
      kind: TestKind.full,
      pattern: hasAll ? kPaperPattern : {'TT': n},
    );
  }

  /// Every test of [year]: NIMI sets, PYQ sets, then the full mock test.
  List<MockTest> tests(int year) => [
    for (final k in [TestKind.nimi, TestKind.pyq])
      for (final m in modules(k, year)) ...m.sets,
    ?fullTest(year),
  ];
}

/// The questions to show: a set keeps the file's order; a full paper draws a
/// fresh set each time, subject by subject.
List<Question> paperFor(MockTest t, [Random? rnd]) {
  if (!t.full) return t.questions;
  final r = rnd ?? Random();
  return [
    for (final e in t.pattern.entries)
      ...(t.questions.where((q) => q.section == e.key).toList()..shuffle(r))
          .take(e.value),
  ];
}

/// Question banks by trade id.
final Map<String, QuestionBank> questionBanks = {};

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

  Result finish() => Result(test, questions, List.of(chosen), secondsUsed);
}

class Result {
  Result(this.test, this.questions, this.chosen, this.seconds);
  final MockTest test;
  final List<Question> questions;
  final List<int?> chosen;
  final int seconds;

  bool isRight(int i) => chosen[i] != null && questions[i].isRight(chosen[i]!);
  int get right =>
      List.generate(questions.length, isRight).where((x) => x).length;
  int get skipped => chosen.where((c) => c == null).length;
  int get wrong => questions.length - right - skipped;
  int get percent =>
      questions.isEmpty ? 0 : (right * 100 / questions.length).round();

  /// Right answers out of questions, per module.
  Map<String, (int, int)> byChapter() {
    final m = <String, (int, int)>{};
    for (var i = 0; i < questions.length; i++) {
      final (r, n) = m[questions[i].chapter] ?? (0, 0);
      m[questions[i].chapter] = (r + (isRight(i) ? 1 : 0), n + 1);
    }
    return m;
  }
}
