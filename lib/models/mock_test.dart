import 'dart:convert';
import 'dart:math';

/// Where the question files live: one file per trade, `tests/<trade>.json`
/// on the main branch. Editing a file changes the tests in every app within
/// a few minutes, without a new APK. See TESTS.md.
String testFileUrl(String tradeId) =>
    'https://raw.githubusercontent.com/sarveshcpawar-coder/iti-trades-app/main/tests/$tradeId.json';

/// One multiple-choice question (a PYQ or a practice question).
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

  /// Optional picture (diagram) as an https address.
  final String image;

  /// Optional Bunny video id that explains the answer, and the second to
  /// start at.
  final String video;
  final int videoAt;

  /// Where the question came from, like "CBT 2023".
  final String source;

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
      image: s('image').startsWith('https://') ? s('image') : '',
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

/// A test the trainee can start: one chapter, or a full-length paper.
class MockTest {
  const MockTest({
    required this.id,
    required this.tradeId,
    required this.title,
    required this.year,
    required this.questions,
    required this.minutes,
    this.full = false,
  });
  final String id;
  final String tradeId;
  final String title;
  final int year;
  final List<Question> questions;
  final int minutes;
  final bool full;
}

/// One trade's question file.
class QuestionBank {
  const QuestionBank({
    required this.tradeId,
    required this.questions,
    this.fullQuestions = 50,
    this.fullMinutes = 60,
    this.minutesPerQuestion = 1.2,
  });
  final String tradeId;
  final List<Question> questions;

  /// Size and time of a full-length test (DGT style).
  final int fullQuestions;
  final int fullMinutes;

  /// Time allowed per question in a chapter test.
  final double minutesPerQuestion;

  /// Reads a question file; null if it is not valid.
  static QuestionBank? parse(String text) {
    try {
      final j = jsonDecode(text);
      if (j is! Map || j['trade'] is! String || j['questions'] is! List) {
        return null;
      }
      final full = j['full_test'] is Map ? j['full_test'] as Map : const {};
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
        fullQuestions: full['questions'] is int ? full['questions'] as int : 50,
        fullMinutes: full['minutes'] is int ? full['minutes'] as int : 60,
        minutesPerQuestion: mpq is num && mpq > 0 ? mpq.toDouble() : 1.2,
      );
    } catch (_) {
      return null;
    }
  }

  Set<int> get years => {for (final q in questions) q.year};

  /// Chapters of [year], in file order.
  List<String> chapters(int year) => [
    ...{
      for (final q in questions)
        if (q.year == year) q.chapter,
    },
  ];

  /// One test per chapter, then the full-length test, for [year].
  List<MockTest> tests(int year) {
    final out = <MockTest>[];
    final chs = chapters(year);
    for (var i = 0; i < chs.length; i++) {
      final qs = questions
          .where((q) => q.year == year && q.chapter == chs[i])
          .toList();
      out.add(
        MockTest(
          id: '$tradeId-y$year-c${i + 1}',
          tradeId: tradeId,
          title: chs[i],
          year: year,
          questions: qs,
          minutes: max(1, (qs.length * minutesPerQuestion).ceil()),
        ),
      );
    }
    final all = questions.where((q) => q.year == year).toList();
    if (all.isNotEmpty) {
      final n = min(fullQuestions, all.length);
      out.add(
        MockTest(
          id: '$tradeId-y$year-full',
          tradeId: tradeId,
          title: 'Full-length test',
          year: year,
          questions: all,
          minutes: max(1, (fullMinutes * n / fullQuestions).ceil()),
          full: true,
        ),
      );
    }
    return out;
  }
}

/// A full-length test draws a fresh set of questions each time, spread over
/// the chapters; a chapter test keeps the file's order.
List<Question> paperFor(MockTest t, QuestionBank bank, [Random? rnd]) {
  if (!t.full) return t.questions;
  final r = rnd ?? Random();
  final n = min(bank.fullQuestions, t.questions.length);
  final pool = [...t.questions]..shuffle(r);
  return pool.take(n).toList();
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
  int current = 0;
  int secondsUsed = 0;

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

  bool isRight(int i) => chosen[i] == questions[i].answer;
  int get right =>
      List.generate(questions.length, isRight).where((x) => x).length;
  int get skipped => chosen.where((c) => c == null).length;
  int get wrong => questions.length - right - skipped;
  int get percent =>
      questions.isEmpty ? 0 : (right * 100 / questions.length).round();

  /// Right answers out of questions, per chapter.
  Map<String, (int, int)> byChapter() {
    final m = <String, (int, int)>{};
    for (var i = 0; i < questions.length; i++) {
      final (r, n) = m[questions[i].chapter] ?? (0, 0);
      m[questions[i].chapter] = (r + (isRight(i) ? 1 : 0), n + 1);
    }
    return m;
  }
}
