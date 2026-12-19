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
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final file = File('tests/plumber.json').readAsStringSync();

  test('the plumber question file is valid and matches the app copy', () {
    expect(File('assets/tests/plumber.json').readAsStringSync(), file);
    final b = QuestionBank.parse(file)!;
    expect(b.tradeId, 'plumber');
    expect(b.questions.length, 10);
    expect(b.chapters(1), ['Safety', 'Pipes and fittings', 'Plumbing tools']);
    final tests = b.tests(1);
    expect(tests.length, 4);
    expect(tests.last.full, isTrue);
    expect(tests.first.questions.length, 3);
    expect(b.questions.first.video, isNotEmpty);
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

  test('full-length test picks at most full_test.questions', () {
    final b = QuestionBank.parse(
      file.replaceFirst('"questions": 50', '"questions": 4'),
    )!;
    final full = b.tests(1).last;
    expect(paperFor(full, b, Random(1)).length, 4);
    expect(full.minutes, 60);
    expect(QuestionBank.parse(file)!.tests(1).last.minutes, 12);
  });

  test('palette states and score follow the DGT rules', () {
    final b = QuestionBank.parse(file)!;
    final t = b.tests(1).first;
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
    a.chosen[2] = (t.questions[2].answer + 1) % 4;
    final r = a.finish();
    expect((r.right, r.wrong, r.skipped), (1, 1, 1));
    expect(r.percent, 33);
  });

  test('instructors see the tests under Mock papers', () {
    applyQuestionFile(file);
    final items = contentFor('plumber', ModuleKind.mockPapers, 1);
    expect(items.single.isTests, isTrue);
    expect(items.single.testsTrade, 'plumber');
  });

  Future<void> pump(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    applyQuestionFile(file);
    final state = AppState();
    await tester.pumpWidget(
      AppScope(
        state: state,
        child: MaterialApp(
          theme: K.theme(),
          home: const TestsScreen(tradeIds: ['plumber']),
        ),
      ),
    );
    await tester.pumpAndSettle();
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
    });
    await tester.pump();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('shots/$name.png'),
    );
  }

  testWidgets('take a chapter test on a phone and see the result', (
    tester,
  ) async {
    await pump(tester, const Size(390, 844));
    await shot(tester, '1-tests');
    await tester.tap(find.byKey(const Key('test-plumber-y1-c1')));
    await tester.pumpAndSettle();
    await shot(tester, '2-instructions');
    await tester.ensureVisible(find.byKey(const Key('startTest')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('startTest')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    // Q1 right, Q2 marked without an answer, Q3 wrong.
    await tester.tap(find.byKey(const Key('option2')));
    await tester.pump();
    await shot(tester, '3-question');
    await tester.tap(find.byKey(const Key('saveNext')));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.byKey(const Key('markNext')));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.byKey(const Key('option0')));
    await tester.tap(find.byKey(const Key('saveNext')));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    await shot(tester, '4-palette');
    await tester.tap(find.byKey(const Key('submit')));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(const Key('confirmSubmit')));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('1 / 3'), findsOneWidget);
    expect(find.byKey(const Key('video1')), findsOneWidget);
    await shot(tester, '5-result');
  });

  testWidgets('laptop shows the palette beside the question', (tester) async {
    await pump(tester, const Size(1280, 800));
    await tester.tap(find.byKey(const Key('test-plumber-y1-full')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('startTest')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('startTest')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const Key('submit')), findsOneWidget);
    expect(find.byKey(const Key('openPalette')), findsNothing);
    await shot(tester, '6-laptop');
  });
}
