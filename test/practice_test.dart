import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:iti_trades/main.dart';
import 'package:iti_trades/models/mock_test.dart';
import 'package:iti_trades/screens/mock_test/tests_screen.dart';
import 'package:iti_trades/state/app_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> load() async {
  final s = AppState();
  await s.load();
  return s;
}

void main() {
  setUp(() {
    for (final id in ['plumber', 'electrician']) {
      applyQuestionFile(File('assets/tests/$id.json').readAsStringSync());
    }
    SharedPreferences.setMockInitialValues({
      'user_name': 'Rahul More',
      'user_phone': '9876543210',
      'user_role': 'trainee',
    });
  });
  tearDown(questionBanks.clear);

  MockTest full() => questionBanks['plumber']!.fullTests(1).first;

  test('an unfinished test comes back as it was', () async {
    for (final t in [
      full(),
      questionBanks['plumber']!.fullTest(1)!,
      questionBanks['plumber']!.subject('ES', 1)!.sets.last,
      questionBanks['electrician']!.subject('ES', 1)!.sets.first,
      questionBanks['plumber']!.modules(TestKind.pyq, 1).first.sets.first,
    ]) {
      final a = Attempt(t, paperFor(t));
      a.chosen[2] = 1;
      a.marked[4] = true;
      a.checked[2] = true;
      a
        ..go(5)
        ..secondsUsed = 90
        ..lang = QLang.marathi;
      await (await load()).keepTest(a);

      final b = Attempt.fromJson((await load()).openTests.first)!;
      expect(b.test.id, t.id);
      expect(b.questions.map((q) => q.id), a.questions.map((q) => q.id));
      expect(b.chosen, a.chosen);
      expect(b.marked, a.marked);
      expect(b.checked, a.checked);
      expect(b.visited, a.visited);
      expect((b.current, b.secondsUsed, b.lang), (5, 90, QLang.marathi));
    }
    // Only the newest three are kept.
    expect((await load()).openTests.length, 3);
  });

  test('a test whose questions changed is not opened', () {
    final j = Attempt(full(), paperFor(full())).toJson();
    (j['q'] as List)[0] = 'gone';
    expect(Attempt.fromJson(j), isNull);
    expect(Attempt.fromJson({'t': 5}), isNull);
  });

  test('wrong questions leave the list once answered right', () async {
    final s = await load();
    final t = full();
    final a = Attempt(t, paperFor(t));
    int wrong(Question q) => [0, 1, 2, 3].firstWhere((i) => !q.isRight(i));
    for (var i = 0; i < 3; i++) {
      a.chosen[i] = wrong(a.questions[i]);
    }
    a.chosen[3] = a.questions[3].answer;
    await s.keepTest(a);
    await s.finishTest(a.finish());
    expect(s.openTests, isEmpty);
    expect(s.wrongQuestions.length, 3);
    expect(Result.fromJson(s.pastTests.single)!.right, 1);

    final p = wrongTest(s.wrongQuestions, 'plumber', 1)!;
    expect(p.length, 3);
    expect(wrongTest(s.wrongQuestions, 'plumber', 2), isNull);
    final b = Attempt(p, paperFor(p));
    b.chosen[0] = b.questions[0].answer;
    b.chosen[1] = wrong(b.questions[1]);
    await s.finishTest(b.finish());
    expect(s.wrongQuestions.length, 2);
    // Practice is not a result, and has no best score.
    expect(s.pastTests.length, 1);
    expect(s.bestScores.keys, [t.id]);

    final again = await load();
    expect(again.wrongQuestions, s.wrongQuestions);
    expect(jsonEncode(again.pastTests), jsonEncode(s.pastTests));
  });

  testWidgets('leave a test, continue it, then see the past result', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final s = await load();
    await tester.pumpWidget(KaushalyaApp(state: s));
    await tester.pumpAndSettle();
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    nav.push(
      MaterialPageRoute<void>(
        builder: (_) => const TestsScreen(tradeIds: ['plumber']),
      ),
    );
    await tester.pumpAndSettle();
    Future<void> tap(Finder f) async {
      await tester.scrollUntilVisible(
        f,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    expect(find.text('My practice'), findsNothing);
    await tap(find.byKey(const Key('full-1')));
    await tap(find.byKey(const Key('startTest')));
    await tap(find.byKey(const Key('option1')));
    await tester.tap(find.byTooltip('Leave test'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Your answers are kept'), findsOneWidget);
    await tester.tap(find.text('Leave'));
    await tester.pumpAndSettle();

    final id = full().id;
    expect(find.textContaining('1 of 75 answered'), findsOneWidget);
    await tester.tap(find.byKey(Key('continue-$id')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('openPalette')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirmSubmit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.byKey(Key('continue-$id')), findsNothing);
    await tap(find.byKey(const Key('pastResults')));
    await tester.tap(find.byKey(const Key('past-0')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('score')), findsOneWidget);
    await tap(find.byKey(const Key('seeAnswers')));
    await tester.tap(find.byKey(const Key('cell0')));
    await tester.pumpAndSettle();
    expect(find.text('Report this question'), findsWidgets);
  });
}
