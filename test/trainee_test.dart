import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:iti_trades/screens/trainee/progress_tab.dart';
import 'package:iti_trades/screens/mock_test/tests_screen.dart';
import 'package:iti_trades/main.dart';
import 'package:iti_trades/models/account.dart';
import 'package:iti_trades/models/labs.dart';
import 'package:iti_trades/models/mock_test.dart';
import 'package:iti_trades/models/video_manifest.dart';
import 'package:iti_trades/screens/trainee/lab_tab.dart';
import 'package:iti_trades/screens/video_screen.dart';
import 'package:iti_trades/state/app_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const videos = '''
{"library":1,"videos":[
 {"trade":"plumber","years":[1],"folder":"1.2 Hand Tools","title":"1.2 Hand tools","subtitle":"LO 1.2.9–12","id":"v2"},
 {"trade":"plumber","years":[1],"folder":"1.2 Hand Tools","title":"1.2 Marking","subtitle":"LO 1.2.5–8","id":"v1"},
 {"trade":"plumber","years":[1],"folder":"1.10 Pumps","title":"1.10 Pumps","id":"v10"},
 {"trade":"all","years":[1,2],"folder":"Safety","title":"Workshop safety","id":"vs"}]}''';

const questions = '''
{"trade":"plumber","questions":[
 {"id":"a","chapter":"Hand tools","q":"Q1","options":["x","y"],"answer":0},
 {"id":"b","chapter":"Pumps","q":"Q2","options":["x","y"],"answer":0}]}''';

Future<AppState> start(
  WidgetTester tester,
  Size size, {
  String trade = 'plumber',
}) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  VideoScreen.usePlayer = false;
  LabScreen.usePage = false;
  addTearDown(() {
    VideoScreen.usePlayer = true;
    LabScreen.usePage = true;
    manifestVideos.clear();
    questionBanks.clear();
  });
  SharedPreferences.setMockInitialValues({});
  applyVideoManifest(videos);
  applyQuestionFile(questions);
  final state = AppState();
  await state.load();
  await state.signUp(
    Profile(
      role: Role.trainee,
      first: 'Rahul',
      last: 'More',
      iti: 'Govt ITI',
      phone: '9811111111',
      trades: [trade],
    ),
  );
  await tester.pumpWidget(KaushalyaApp(state: state));
  await tester.pumpAndSettle();
  return state;
}

Future<void> tab(WidgetTester tester, AppState state, int i) async {
  state.showTab(i);
  await tester.pumpAndSettle();
}

void main() {
  test('the task list matches the lab page', () {
    for (final lab in labs) {
      final page = File('online/${lab.asset.substring(5)}.html')
          .readAsStringSync();
      for (final t in lab.tasks) {
        expect(
          page,
          matches(
            RegExp(
              "${t.key}['\"]?[:,][^\\n]{0,60}?title: ?(['\"])"
              "(Task \\d+: )?${RegExp.escape(t.title)}\\1",
            ),
          ),
          reason: t.key,
        );
      }
      expect(page, contains('function startTask('));
      expect(page, contains('kaushalyaLab'));
      expect(page, isNot(contains('href="index.html"')));
    }
  });

  test('watched percent only goes up, and the end counts as finished', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    final s = AppState()
      ..watched('v', 50, 100)
      ..watched('v', 10, 100)
      ..watched('w', 5, 0);
    expect(s.watchedPercent('v'), 50);
    expect(s.watchedPercent('w'), 0);
    s.watched('v', 96, 100);
    expect(s.isWatched('v'), isTrue);
  });

  test('lab messages', () {
    expect(LabResult.parse('junk'), isNull);
    final r = LabResult.parse(
      '{"task":"task1","score":83,"issues":[{"sev":"err","en":"Open","mr":"x"}]}',
    )!;
    expect((r.passed, r.issues.single.level), (false, IssueLevel.mistake));
    expect(
      [labStars(100), labStars(95), labStars(75), labStars(20)],
      [3, 2, 1, 0],
    );
  });

  for (final (name, size) in [
    ('small phone', const Size(320, 640)),
    ('phone', const Size(392, 850)),
    ('laptop', const Size(1366, 768)),
  ]) {
    testWidgets('$name: every trainee tab fits', (tester) async {
      final s = await start(tester, size);
      s
        ..watched('v2', 40, 100)
        ..lastVideo = 'v2';
      await s.saveScore('plumber-y1-nimi-m1-s1', 40);
      await s.saveLabScore('pipe_fitting/task1', 95);
      expect(find.byKey(const Key('tile-Tests')), findsOneWidget);
      for (final (i, t) in [
        'Videos',
        'Digital lab',
        'My progress',
        'Profile',
      ].indexed) {
        await tab(tester, s, i + 1);
        expect(find.text(t), findsWidgets);
      }
    });
  }

  testWidgets('continue card, folders in order, and finishing a video', (
    tester,
  ) async {
    final s = await start(tester, const Size(392, 850));
    expect(find.text('Watch next'), findsOneWidget);
    expect(find.text('Workshop safety'), findsOneWidget);
    await tab(tester, s, 1);
    double y(String f) => tester.getTopLeft(find.byKey(Key('videos_$f'))).dy;
    expect(y('Safety') < y('1.2 Hand Tools'), isTrue);
    expect(y('1.2 Hand Tools') < y('1.10 Pumps'), isTrue);

    await tester.tap(find.byKey(const Key('videos_1.2 Hand Tools')));
    await tester.pumpAndSettle();
    double v(String id) => tester.getTopLeft(find.byKey(Key('video_$id'))).dy;
    expect(v('v1') < v('v2'), isTrue);
    await tester.ensureVisible(find.byKey(const Key('video_v2')));
    await tester.tap(find.byKey(const Key('video_v2')));
    await tester.pumpAndSettle();
    expect(s.lastVideo, 'v2');
    s
      ..watched('v1', 99, 100)
      ..watched('v2', 99, 100);
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    nav.pop();
    await tester.pumpAndSettle();
    nav.pop();
    await tester.pumpAndSettle();
    expect(find.textContaining('finished'), findsWidgets);
    await tester.tap(find.byKey(const Key('unfinished')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('videos_1.2 Hand Tools')), findsNothing);
  });

  testWidgets('lab check shows the result, saves stars, goes to next task', (
    tester,
  ) async {
    final s = await start(tester, const Size(392, 850));
    await tab(tester, s, 2);
    await tester.tap(find.byKey(const Key('lab_task1')));
    await tester.pumpAndSettle();
    LabScreenState lab() => tester.state(find.byType(LabScreen));
    lab().onLab(
      '{"task":"task1","score":76,"issues":[{"sev":"err","en":"Open pipe end","mr":"उघडे"}]}',
    );
    await tester.pumpAndSettle();
    expect(find.text('Almost there'), findsOneWidget);
    expect(find.text('Open pipe end'), findsOneWidget);
    expect(find.byKey(const Key('nextTask')), findsNothing);
    await tester.tap(find.byKey(const Key('backToBoard')));
    await tester.pumpAndSettle();
    lab().onLab('{"task":"task1","score":100,"issues":[]}');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('nextTask')));
    await tester.pumpAndSettle();
    expect(find.text('Geyser line'), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();
    expect(find.text('1 of 15 tasks done'), findsOneWidget);

    final again = AppState();
    await again.load();
    expect(again.labScores['pipe_fitting/task1'], 100);
  });

  testWidgets('progress names the weak chapter and its video', (tester) async {
    final s = await start(tester, const Size(392, 850));
    await tab(tester, s, 3);
    expect(find.byKey(const Key('takeTest')), findsOneWidget);
    await s.saveScore('plumber-y1-nimi-m1-s1', 40);
    await s.saveScore('plumber-y1-nimi-m2-s1', 80);
    await tester.pumpAndSettle();
    expect(find.text('60%'), findsOneWidget);
    expect(find.byKey(const Key('weakChapter')), findsOneWidget);
    expect(find.text('Watch 1.2 Hand tools'), findsOneWidget);
  });

  testWidgets('a trade without a lab says it is coming', (tester) async {
    final s = await start(tester, const Size(392, 850), trade: 'copa');
    await tab(tester, s, 2);
    expect(find.text('The COPA lab is coming'), findsOneWidget);
  });

  testWidgets('Wireman practises in the electrical lab, in both years', (
    tester,
  ) async {
    final s = await start(tester, const Size(392, 850), trade: 'wireman');
    await tab(tester, s, 2);
    expect(find.text('Electrical Trades Lab'), findsOneWidget);
    expect(find.text('0 of 16 tasks done'), findsOneWidget);
    expect(find.byKey(const Key('lab_b1')), findsOneWidget);
    await tab(tester, s, 1);
    expect(find.byKey(const Key('year_2')), findsOneWidget);
  });

  testWidgets('home opens the question bank and the mock tests', (
    tester,
  ) async {
    await start(tester, const Size(392, 850));
    for (final (tile, reading) in [('Question bank', true), ('Tests', false)]) {
      await tester.ensureVisible(find.byKey(Key('tile-$tile')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key('tile-$tile')));
      await tester.pumpAndSettle();
      final page = tester.widget<TestsScreen>(find.byType(TestsScreen));
      expect(page.reading, reading);
      expect(page.tradeIds, ['plumber']);
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();
    }
  });

  test('sets of one chapter are averaged, the full paper is left out', () {
    MockTest t(String title, TestKind kind) => MockTest(
      id: title,
      tradeId: 'plumber',
      title: title,
      year: 1,
      questions: const [],
      minutes: 1,
      kind: kind,
    );
    expect(
      chapterScores([
        (t('Safety · Set 1', TestKind.nimi), 40),
        (t('Safety · Set 2', TestKind.nimi), 61),
        (t('Threading', TestKind.pyq), 90),
        (t('Random test', TestKind.full), 10),
      ]),
      {'Safety': 51, 'Threading': 90},
    );
  });
}
