import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iti_trades/models/catalog.dart';
import 'package:iti_trades/models/content.dart';
import 'package:iti_trades/models/mock_test.dart';
import 'package:iti_trades/screens/mock_test/tests_screen.dart';
import 'package:iti_trades/state/app_state.dart';
import 'package:iti_trades/theme.dart';
import 'package:iti_trades/widgets/answer_paper.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A made-up Fitter file: theory modules of 3 and 146 questions, and PYQs in
/// every subject so the full paper can be drawn.
String sampleFile() {
  Map<String, Object?> q(String id, String kind, String chapter, int i) => {
    'id': id,
    'kind': kind,
    'year': 1,
    if (kind == 'nimi') 'sem': 1,
    'chapter': chapter,
    'q': 'Question $id?',
    'q_mr': 'प्रश्न $id?',
    'options': ['Right $id', 'Wrong one', 'Wrong two', 'Wrong three'],
    'options_mr': ['बरोबर', 'चूक १', 'चूक २', 'चूक ३'],
    'answer': 0,
    if (kind == 'pyq') ...{
      'explain_mr': 'कारण $id',
      'asked': [2024, 2026],
    },
  };
  return jsonEncode({
    'trade': 'fitter',
    'questions': [
      for (var i = 0; i < 3; i++) q('s$i', 'nimi', 'Safety', i),
      for (var i = 0; i < 146; i++) q('b$i', 'nimi', 'Basic Fitting', i),
      for (final (sec, n) in [('TT', 45), ('WCS', 8), ('ED', 7), ('ES', 60)])
        for (var i = 0; i < n; i++)
          {...q('$sec$i', 'pyq', 'Topic $sec', i), 'section': sec},
      {...q('old', 'pyq', 'Old topic', 0), 'old': true},
    ],
  });
}

void main() {
  final file = sampleFile();

  test('sets are equal, never above 50, and lose no question', () {
    expect(setSizes(146), [49, 49, 48]);
    expect(setSizes(225), [45, 45, 45, 45, 45]);
    expect(setSizes(50), [50]);
    expect(setSizes(51), [26, 25]);
    expect(setSizes(20), [20]);
    expect(setSizes(0), isEmpty);
    for (var n = 1; n < 400; n++) {
      final s = setSizes(n);
      expect(s.fold(0, (a, b) => a + b), n);
      expect(s.reduce(max) <= 50 && s.reduce(max) - s.reduce(min) <= 1, true);
    }
  });

  test('modules, sets and the full paper come from the file', () {
    final b = QuestionBank.parse(file)!;
    final nimi = b.modules(TestKind.nimi, 1);
    expect(nimi.map((m) => (m.title, m.sets.length)), [
      ('Safety', 1),
      ('Basic Fitting', 3),
    ]);
    final set2 = nimi.last.sets[1];
    expect((set2.from, set2.length, set2.minutes), (50, 49, 59));
    expect(set2.title, 'Basic Fitting · Set 2');
    expect(b.modules(TestKind.pyq, 1).length, 5);
    final full = b.fullTest(1)!;
    expect((full.length, full.minutes), (75, 120));
    final paper = paperFor(full, Random(1));
    expect(paper.map((q) => q.id).toSet().length, 75);
    for (final e in kPaperPattern.entries) {
      expect(paper.where((q) => q.section == e.key).length, e.value);
    }
    expect(paper.any((q) => q.old), isFalse);
    final ids = b.tests(1).map((t) => t.id).toList();
    expect(ids.toSet().length, ids.length);
    expect(ids.length, 1 + 3 + 1 + 1 + 1 + 2 + 1 + 1);
  });

  test('a trade with only theory questions gets a theory paper', () {
    final j = jsonDecode(file) as Map;
    final b = QuestionBank.parse(
      jsonEncode({
        'trade': 'welder',
        'questions': (j['questions'] as List)
            .where((q) => q['kind'] == 'nimi')
            .toList(),
      }),
    )!;
    final full = b.fullTest(1)!;
    expect((full.length, full.minutes), (50, 60));
    expect(paperFor(full).length, 50);
  });

  test('Full Test 1, 2 and 3 are fixed and share no question', () {
    questionBanks.clear();
    for (final id in ['fitter', 'plumber', 'wireman', 'electrician', 'copa']) {
      final b = QuestionBank.parse(
        File('assets/tests/$id.json').readAsStringSync(),
      )!;
      for (final y in b.years) {
        final papers = b.fullTests(y);
        expect(papers.length, 3, reason: '$id year $y');
        final ids = [for (final p in papers) ...paperFor(p).map((q) => q.id)];
        expect(ids.toSet().length, ids.length, reason: '$id year $y');
        for (final p in papers) {
          expect(paperFor(p), paperFor(p));
          expect(p.questions.length, p.length);
          for (final e in p.pattern.entries) {
            expect(
              p.questions.where((q) => q.section == e.key).length,
              e.value,
            );
          }
        }
        final all = b.allTests(y).map((t) => t.id).toList();
        expect(all.toSet().length, all.length);
      }
    }
    // The sample has 7 drawing questions: enough for one paper only.
    expect(QuestionBank.parse(file)!.fullTests(1).length, 1);
  });

  test('modules follow the 2025 syllabus; moved ones keep their test ids', () {
    QuestionBank bank(String t) =>
        QuestionBank.parse(File('assets/tests/$t.json').readAsStringSync())!;
    List<String> titles(QuestionBank b, int y) => [
      for (final m in b.modules(TestKind.nimi, y)) m.title,
    ];
    final w = bank('wireman');
    expect(titles(w, 1), containsAll(['DC Motors', 'Transformer']));
    expect(titles(w, 1), isNot(contains('Computer practice')));
    expect(titles(w, 2), containsAll(['Illumination', 'Commercial wiring']));
    expect(titles(w, 2), isNot(contains('Transformer')));
    for (final y in [1, 2]) {
      final mods = w.modules(TestKind.nimi, y);
      expect({for (final m in mods) (m.sem, m.code)}.length, mods.length);
    }
    String id(QuestionBank b, int y, String title) => b
        .modules(TestKind.nimi, y)
        .firstWhere((m) => m.title == title)
        .sets
        .first
        .id;
    expect(id(w, 1, 'DC Generator'), 'wireman-y2-nimi-m3-s1');
    expect(id(w, 2, 'Illumination'), 'wireman-y1-nimi-m14-s1');

    // Hidden modules do not shift the ids after them.
    final c = bank('copa');
    expect(titles(c, 1), isNot(contains('Programming with VBA')));
    expect(id(c, 1, 'E - Commerce'), 'copa-y1-nimi-m14-s1');
    expect(c.fullTest(1)!.questions.any((q) => q.hidden), isFalse);
    final p = bank('plumber');
    expect(titles(p, 1), isNot(contains('Welding')));
    expect(titles(p, 1), contains('Soldering'));
    expect(id(p, 1, 'Mason Work'), 'plumber-y1-nimi-m7-s1');

    // Topics the 2025 syllabus added.
    expect(titles(c, 1), isNot(contains('Database Management Systems')));
    expect(titles(c, 1), containsAll(['Python Programming', 'MySQL Database']));
    expect(
      titles(bank('electrician'), 2),
      contains('Electric Vehicle Charging'),
    );
    expect(
      titles(w, 2),
      contains('Smart Wiring, EV Charging and Cable Jointing'),
    );
    expect(
      w.modules(TestKind.nimi, 1).where((m) => m.title == 'Earthing').length,
      1,
    );
  });

  test('subject tests; employability is shared by every trade', () {
    questionBanks.clear();
    for (final id in ['wireman', 'electrician', 'fitter']) {
      applyQuestionFile(File('assets/tests/$id.json').readAsStringSync());
    }
    final fitter = questionBanks['fitter']!;
    final el = questionBanks['electrician']!;
    expect(fitter.subject('WCS', 1)!.questions.length, 20);
    expect(fitter.subject('ED', 2)!.questions.length, 23);
    expect(el.subject('WCS', 1), isNull);
    final shared = el.subject('ES', 1)!.questions;
    expect(shared.length, greaterThan(225));
    expect(shared, fitter.subject('ES', 1)!.questions);
    expect(
      {for (final q in shared) (q.q, q.options[q.answer])}.length,
      shared.length,
    );
    questionBanks.clear();
  });

  test('bad questions are skipped, a bad file is refused', () {
    final b = QuestionBank.parse('''{"trade":"fitter","questions":[
      {"id":"a","q":"ok?","options":["x","y"],"answer":1},
      {"id":"b","q":"answer out of range","options":["x","y"],"answer":2},
      {"id":"a","q":"duplicate id","options":["x","y"],"answer":0},
      {"id":"c","q":"one option","options":["x"],"answer":0}
    ]}''')!;
    expect(b.questions.map((q) => q.id), ['a']);
    expect(QuestionBank.parse('not json'), isNull);
    expect(QuestionBank.parse('{"questions":[]}'), isNull);
  });

  test('two options with the same text both count as right', () {
    final q = QuestionBank.parse('''{"trade":"copa","questions":[
      {"id":"a","q":"?","options":["N","N","M","P"],"answer":1}
    ]}''')!.questions.single;
    expect(
      [for (var i = 0; i < 4; i++) q.isRight(i)],
      [true, true, false, false],
    );
  });

  test('palette states and score follow the DGT rules', () {
    final t = QuestionBank.parse(file)!.tests(1).first;
    final a = Attempt(t, t.questions);
    expect(a.state(0), QState.notAnswered);
    expect(a.state(1), QState.notVisited);
    a.chosen[0] = t.questions[0].answer;
    expect(a.state(0), QState.answered);
    a.marked[0] = true;
    expect(a.state(0), QState.answeredMarked);
    a.go(1);
    a.marked[1] = true;
    expect(a.state(1), QState.marked);
    a.go(2);
    a.chosen[2] = 1;
    final r = a.finish();
    expect((r.right, r.wrong, r.skipped), (1, 1, 1));
    expect(r.percent, 33);
  });

  test('instructors see the tests under Mock papers', () {
    applyQuestionFile(file);
    final items = contentFor('fitter', ModuleKind.mockPapers, 1);
    expect(items.single.isTests, isTrue);
    expect(items.single.testsTrade, 'fitter');
  });

  // The real question files.
  for (final f in Directory(
    'assets/tests',
  ).listSync().whereType<File>().where((f) => f.path.endsWith('.json'))) {
    test('${f.path} is complete', () {
      final text = f.readAsStringSync();
      final b = QuestionBank.parse(text)!;
      final raw = (jsonDecode(text) as Map)['questions'] as List;
      expect(b.questions.length, raw.length, reason: 'no question is skipped');
      expect(f.path, endsWith('${b.tradeId}.json'));
      expect(b.years, {
        for (var y = 1; y <= tradeById(b.tradeId).years; y++) y,
      });
      for (final q in b.questions) {
        expect(q.options.length, 4, reason: q.id);
        expect(q.kind == TestKind.pyq, q.asked.isNotEmpty, reason: q.id);
        if (q.kind == TestKind.pyq) {
          expect(q.explainMr, isNotEmpty, reason: q.id);
        }
        for (final p in [q.image, ...q.optionImages]) {
          if (p.isNotEmpty) {
            expect(File('assets/tests/img/$p.png').existsSync(), true);
          }
        }
      }
      for (final y in b.years) {
        final inSets = [
          for (final t in b.tests(y))
            if (!t.full) ...t.questions.map((q) => q.id),
        ];
        expect(inSets.toSet().length, inSets.length);
        expect(
          inSets.length,
          b.questions.where((q) => q.year == y && !q.hidden).length,
        );
        expect(b.fullTest(y), isNotNull);
      }
    });
  }

  Future<AppState> pump(
    WidgetTester tester,
    Size size, {
    bool reading = false,
  }) async {
    tester.view.physicalSize = size * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    questionBanks.clear();
    final real = File('assets/tests/fitter.json');
    applyQuestionFile(
      Platform.environment['SHOTS'] != null && real.existsSync()
          ? real.readAsStringSync()
          : file,
    );
    final state = AppState();
    await tester.pumpWidget(
      AppScope(
        state: state,
        child: MaterialApp(
          theme: K.theme(),
          home: TestsScreen(tradeIds: const ['fitter'], reading: reading),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return state;
  }

  // Screenshots for review: SHOTS=<flutter root> flutter test --update-goldens
  Future<void> shot(WidgetTester tester, String name) async {
    final root = Platform.environment['SHOTS'];
    if (root == null) return;
    await tester.runAsync(() async {
      final f = File(
        '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
      );
      final loader = FontLoader('MaterialIcons')
        ..addFont(Future.value(ByteData.view(f.readAsBytesSync().buffer)));
      await loader.load();
      for (final e in find.byType(Image).evaluate()) {
        await precacheImage((e.widget as Image).image, e);
      }
    });
    await tester.pump();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('shots/$name.png'),
    );
  }

  Future<void> tap(WidgetTester tester, String key) async {
    final f = find.byKey(Key(key));
    await tester.ensureVisible(f);
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    await tester.tap(f);
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
  }

  const phone = Size(390, 844);

  testWidgets('trade theory: module, set, test, result without explanations', (
    tester,
  ) async {
    final state = await pump(tester, phone);
    await shot(tester, '1-tests');
    await tap(tester, 'section-nimi');
    await shot(tester, '2-nimi-modules');
    await tap(tester, 'module-2');
    await shot(tester, '3-sets');
    await tap(tester, 'set-2');
    await shot(tester, '4-instructions');
    await tap(tester, 'startTest');
    await tap(tester, 'option0');
    await shot(tester, '5-nimi-question');
    await tap(tester, 'saveNext');
    await tap(tester, 'markNext');
    await tap(tester, 'option1');
    await tap(tester, 'openPalette');
    await shot(tester, '6-palette');
    await tap(tester, 'submit');
    await tap(tester, 'confirmSubmit');
    expect(find.byKey(const Key('score')), findsOneWidget);
    expect(find.byKey(const Key('nextSet')), findsOneWidget);
    expect(find.text('Start Set 3'), findsOneWidget);
    expect(find.text('ANSWERS & EXPLANATIONS'), findsNothing);
    expect(state.bestScores.keys, ['fitter-y1-nimi-m2-s2']);
    await shot(tester, '7-nimi-result');
    await tap(tester, 'seeAnswers');
    await tap(tester, 'cell0');
    expect(find.byKey(const Key('explanation')), findsNothing);
    expect(find.textContaining('orrect'), findsWidgets);
    await shot(tester, '8-nimi-answer');
  });

  testWidgets('PYQ: years, check answer, explanation, clock stops', (
    tester,
  ) async {
    await pump(tester, phone);
    await tap(tester, 'section-pyq');
    await shot(tester, '9-pyq-modules');
    await tap(tester, 'module-1');
    await tap(tester, 'startTest');
    expect(find.textContaining('Asked in 20'), findsOneWidget);
    expect(find.byKey(const Key('explanation')), findsNothing);
    await tap(tester, 'check'); // nothing picked yet: does nothing
    expect(find.byKey(const Key('explanation')), findsNothing);
    await tap(tester, 'option1');
    await shot(tester, '10-pyq-question');
    await tap(tester, 'check');
    expect(find.byKey(const Key('explanation')), findsOneWidget);
    expect(find.text('Correct answer'), findsOneWidget);
    await shot(tester, '11-pyq-explained');
    String time() => tester
        .widgetList<Text>(
          find.descendant(
            of: find.byKey(const Key('timer')),
            matching: find.byType(Text),
          ),
        )
        .last
        .data!;
    final before = time();
    await tester.pump(const Duration(seconds: 5));
    expect(time(), before);
    await tap(tester, 'option0'); // the answer is fixed once checked
    await tap(tester, 'next');
    await tester.pump(const Duration(seconds: 5));
    expect(time(), isNot(before));
    await tap(tester, 'flag');
    await tap(tester, 'num0');
    expect(find.text('Your answer'), findsOneWidget);
    await tap(tester, 'submitPyq');
    await tap(tester, 'confirmSubmit');
    await tap(tester, 'seeAnswers');
    expect(find.text('ANSWERS & EXPLANATIONS'), findsOneWidget);
    expect(find.byKey(const Key('explanation')), findsWidgets);
    await shot(tester, '12-pyq-result');
  });

  testWidgets('question bank shows answers to read', (tester) async {
    await pump(tester, phone, reading: true);
    expect(find.byKey(const Key('full-random')), findsNothing);
    await shot(tester, '13-bank');
    await tap(tester, 'section-pyq');
    await tap(tester, 'module-1');
    expect(find.text('Correct answer'), findsWidgets);
    expect(find.byKey(const Key('explanation')), findsWidgets);
    await shot(tester, '14-bank-read');
  });

  testWidgets('laptop: full paper and PYQ show the palette', (tester) async {
    await pump(tester, const Size(1280, 800));
    await tap(tester, 'full-1');
    await tap(tester, 'startTest');
    expect(find.text('Question 1 of 75'), findsOneWidget);
    expect(find.byKey(const Key('submit')), findsOneWidget);
    expect(find.byKey(const Key('openPalette')), findsNothing);
    await shot(tester, '15-laptop-full');
  });

  testWidgets('full test: marks by subject, then answers', (tester) async {
    await pump(tester, phone);
    await tap(tester, 'full-1');
    await tap(tester, 'startTest');
    expect(find.text('Full Test 1'), findsOneWidget);
    await tap(tester, 'option0');
    await tap(tester, 'openPalette');
    await tap(tester, 'submit');
    expect(find.byKey(const Key('printPaper')), findsNothing);
    await tap(tester, 'confirmSubmit');
    expect(find.text('Workshop calculation'), findsOneWidget);
    expect(find.text('1/38'), findsOneWidget);
    expect(find.byKey(const Key('printPaper')), findsOneWidget);
    await shot(tester, '17-full-result');
    await tap(tester, 'seeAnswers');
    expect(find.text('ANSWERS & EXPLANATIONS'), findsOneWidget);
  });

  testWidgets('answer paper: pages with every question', (tester) async {
    await tester.runAsync(() async {
      final b = QuestionBank.parse(
        File('assets/tests/plumber.json').readAsStringSync(),
      )!;
      final t = b.fullTests(1).first;
      final a = Attempt(t, paperFor(t))..secondsUsed = 5640;
      for (var i = 0; i < 70; i++) {
        a.chosen[i] = i % 4 == 0 ? 1 : a.questions[i].answer;
      }
      const d = PaperDetails(
        course: 'Plumber · 1st year',
        name: 'Rahul Suresh More',
        iti: 'Govt. ITI, Pune',
        instructor: 'S. R. Patil',
      );
      final english = await answerPaperPages(
        (a..lang = QLang.english).finish(),
        d,
      );
      final both = await answerPaperPages((a..lang = QLang.both).finish(), d);
      expect(english.length, greaterThan(3));
      expect(both.length, greaterThan(english.length));
      final pdf = await answerPaperPdf(a.finish(), d);
      expect(String.fromCharCodes(pdf.take(5)), '%PDF-');
      if (Platform.environment['PAPER'] case final dir?) {
        File('$dir/paper.pdf').writeAsBytesSync(pdf);
        for (final (i, p) in both.indexed) {
          File('$dir/both$i.png').writeAsBytesSync(p);
        }
        for (final (i, p) in english.indexed) {
          File('$dir/en$i.png').writeAsBytesSync(p);
        }
      }
    });
  });

  testWidgets('laptop PYQ', (tester) async {
    await pump(tester, const Size(1280, 800));
    await tap(tester, 'section-pyq');
    await tap(tester, 'module-1');
    await tap(tester, 'startTest');
    await tap(tester, 'option0');
    await tap(tester, 'check');
    expect(find.byKey(const Key('explanation')), findsOneWidget);
    await shot(tester, '16-laptop-pyq');
  });
}
