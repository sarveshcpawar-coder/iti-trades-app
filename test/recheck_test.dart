import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:crypto/crypto.dart' show sha1;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iti_trades/main.dart';
import 'package:iti_trades/models/account.dart';
import 'package:iti_trades/models/mock_test.dart';
import 'package:iti_trades/models/register.dart';
import 'package:iti_trades/models/split_up.dart';
import 'package:iti_trades/screens/mock_test/tests_screen.dart';
import 'package:iti_trades/screens/register/attendance_screen.dart';
import 'package:iti_trades/screens/register/diary_page.dart';
import 'package:iti_trades/services/cloud_store.dart';
import 'package:iti_trades/services/identity.dart';
import 'package:iti_trades/services/online_content.dart';
import 'package:iti_trades/state/accounts.dart';
import 'package:iti_trades/state/app_state.dart';
import 'package:iti_trades/widgets/packed_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:shared_preferences/shared_preferences.dart';

import 'class_test.dart' show batch, linked, person, phone;
import 'documents_test.dart' show MemoryCache;

String _sha(String s) => '${sha1.convert(utf8.encode(s))}';

/// A small internet: the list of files, and the files.
class FakeNet {
  final asked = <String>[];
  bool down = false;
  int serial = 1000, latest = 0;
  final files = <String, String>{};

  Future<String?> get(String url) async {
    final name = url.split('/').last;
    asked.add(name);
    if (down) return null;
    if (name != 'index.json') return files[name];
    return jsonEncode({
      'format': 1,
      'serial': serial,
      'latest_build': latest,
      'files': {
        for (final e in files.entries)
          e.key.split('.').first: {
            'file': e.key,
            'sha1': _sha(e.value),
            if (e.key == 'tests-plumber.json') ...{
              'shown': 1,
              'years': [1],
            },
          },
      },
    });
  }
}

String _bank(String trade, String q, {String kind = 'nimi'}) => jsonEncode({
  'trade': trade,
  'questions': [
    {
      'id': '$trade-1',
      'kind': kind,
      'section': 'TT',
      'year': 1,
      'chapter': 'Safety',
      'q': q,
      'options': ['a', 'b'],
      'answer': 0,
      'image': 'pic',
    },
  ],
  'pictures': {
    'pic': base64Encode([1, 2, 3]),
  },
});

void main() {
  late MemoryStore cloud;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    cloud = MemoryStore();
  });
  tearDown(() {
    questionBanks.clear();
    bankInfo.clear();
    employabilityBank = null;
  });

  test('online/ was built again after the last change', () {
    final r = Process.runSync('python3', ['tool/build_online.py', '--check']);
    expect(r.exitCode, 0, reason: '${r.stdout}${r.stderr}');
  });

  group('online files', () {
    test('downloaded once, renewed when changed, kept offline', () async {
      final net = FakeNet()..files['copa.html'] = 'one';
      final cache = MemoryCache();
      OnlineContent start() => OnlineContent(fetch: net.get, cache: cache);

      final a = start();
      await a.open();
      expect(await a.refresh(), isTrue);
      expect(await a.load('copa'), 'one');
      net.asked.clear();
      expect(await a.load('copa'), 'one');
      expect(net.asked, isEmpty);

      // Next start without internet: from the phone.
      net.down = true;
      final b = start();
      await b.open();
      expect(await b.refresh(), isFalse);
      expect(await b.load('copa'), 'one');
      expect(await b.load('welder'), isNull);

      // A correction, with no app update.
      net
        ..down = false
        ..serial = 1001
        ..files['copa.html'] = 'two';
      expect(await b.refresh(), isTrue);
      net.down = true;
      expect(await b.load('copa'), 'one', reason: 'better old than nothing');
      net.down = false;
      expect(await b.load('copa'), 'two');
    });

    test('a broken download is not kept', () async {
      final net = FakeNet()..files['copa.html'] = 'whole page';
      final cache = MemoryCache();
      final c = OnlineContent(
        fetch: (u) async => u.endsWith('copa.html') ? 'half' : await net.get(u),
        cache: cache,
      );
      await c.refresh();
      expect(await c.load('copa'), isNull);
      expect(cache.files, isEmpty);
    });

    testWidgets('tests wait for the questions, and can try again', (
      tester,
    ) async {
      final net = FakeNet()
        ..files['tests-plumber.json'] = _bank('plumber', 'Hard hat?')
        ..files['tests-employability.json'] = _bank(
          'employability',
          'CV?',
          kind: 'pyq',
        );
      final app = AppState(
        accounts: Accounts(store: cloud, identity: PreviewIdentity()),
        online: OnlineContent(fetch: net.get, cache: MemoryCache()),
      );
      await tester.runAsync(() async {
        await app.openOnline();
        net.down = true;
        await app.signUp(person('k', Role.trainee, 'Rahul', 'More'));
      });
      await tester.pumpWidget(
        AppScope(
          state: app,
          child: const MaterialApp(home: TestsScreen(tradeIds: ['plumber'])),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.text('Could not get the questions'), findsOneWidget);
      net.down = false;
      await tester.tap(find.byKey(const Key('retryDownload')));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(seconds: 1)),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('section-nimi')), findsOneWidget);
      expect(questionPicture('pic'), Uint8List.fromList([1, 2, 3]));
    });
  });

  group('when Google ends the login', () {
    test('the app says so, keeps the changes, and saves them later', () async {
      final app = phone(cloud);
      await app.signUp(person('preview', Role.instructor, 'Ravi', 'Patil'));
      cloud.loggedOut = true;
      await app.addBatch(batch());
      await app.flush();
      expect(app.loginEnded, isTrue);
      expect(await cloud.get('x').then((_) => 1, onError: (_) => 0), 0);

      final id = app.accounts.identity as PreviewIdentity;
      id.who = const SignedIn(uid: 'other', email: 'other@gmail.com');
      expect(await app.loginAgain(), contains('preview@gmail.com'));
      expect(app.loginEnded, isTrue);

      id.who = const SignedIn(uid: 'preview', email: 'preview@gmail.com');
      cloud.loggedOut = false;
      expect(await app.loginAgain(), isNull);
      expect(app.loginEnded, isFalse);
      expect(cloud.paths, contains('users/preview/batches/b1'));
    });

    testWidgets('a strip above the tabs offers to log in', (tester) async {
      final app = phone(cloud);
      await app.signUp(person('preview', Role.instructor, 'Ravi', 'Patil'));
      cloud.loggedOut = true;
      await app.refreshLinks();
      await app.load();
      await tester.pumpWidget(KaushalyaApp(state: app));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('loginAgain')), findsOneWidget);
      cloud.loggedOut = false;
      await tester.tap(find.text('Log in again'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('loginAgain')), findsNothing);
    });

    test('no internet is not a lost login', () async {
      final app = phone(cloud);
      await app.signUp(person('t', Role.instructor, 'Ravi', 'Patil'));
      cloud.offline = true;
      await app.refreshLinks();
      expect(app.offline, isTrue);
      expect(app.loginEnded, isFalse);
    });
  });

  test('a corrected instructor name reaches trainees', () async {
    final (teacher, kid) = await linked(cloud);
    await teacher.editProfile(
      Profile.fromJson({...teacher.profile!.toJson(), 'first': 'Ravindra'}),
    );
    final code = await cloud.get('classes/${teacher.profile!.code}');
    expect(code!.data['name'], 'Ravindra Patil');
    await kid.refreshLinks();
    expect(kid.instructorName, 'Ravindra Patil');
  });

  test('going back from the Google login deletes nothing', () async {
    final app = phone(cloud);
    await app.signUp(person('t', Role.instructor, 'Ravi', 'Patil'));
    final before = cloud.paths.toList();
    (app.accounts.identity as PreviewIdentity).who = null;
    expect(await app.deleteAccount(), contains('Nothing was deleted'));
    expect(cloud.paths, before);
    expect(app.profile, isNotNull);
  });

  test('deleting a class ends it for its trainees too', () async {
    final (teacher, kid) = await linked(cloud);
    cloud.offline = true;
    expect(await teacher.removeBatch(teacher.batches.single), isNotNull);
    expect(teacher.batches, hasLength(1), reason: 'needs internet to unlink');
    cloud.offline = false;
    expect(await teacher.removeBatch(teacher.batches.single), isNull);
    await teacher.syncRegister();
    expect(cloud.paths.where((p) => p.contains('batches')), isEmpty);
    expect(cloud.paths.where((p) => p.contains('shared')), isEmpty);
    await kid.refreshLinks();
    expect(kid.myJoin!.status, JoinStatus.declined);
    expect(kid.myBatch, isNull);
  });

  test('lesson ticks follow the person', () async {
    final app = phone(cloud);
    final me = person('k', Role.trainee, 'Rahul', 'More');
    await app.signUp(me);
    await app.saveLessonsDone('plumber', ['1-0-0', '1-0-1']);
    await app.signOut();
    await app.signUp(person('z', Role.trainee, 'Zoya', 'Khan'));
    expect(app.lessonsDone, isEmpty);
    await app.signOut();
    // Another phone, where one more lesson was done offline.
    SharedPreferences.setMockInitialValues({
      'personal_k': jsonEncode({
        'lessons_done': jsonEncode({
          'plumber': ['1-0-2'],
        }),
      }),
    });
    final other = phone(cloud);
    await other.signInWith(me);
    expect(
      other.lessonsDone['plumber'],
      unorderedEquals(['1-0-0', '1-0-1', '1-0-2']),
    );
  });

  testWidgets('a day to come cannot be marked', (tester) async {
    final app = phone(cloud);
    final today = dateOnly(DateTime.now());
    final b = batch();
    // The next day that is not a Sunday or another day off.
    var next = DateTime(today.year, today.month, today.day + 1);
    while (b.kindOf(next) != DayKind.working) {
      next = DateTime(next.year, next.month, next.day + 1);
    }
    await tester.pumpWidget(
      AppScope(
        state: app,
        child: MaterialApp(
          home: AttendanceScreen(batch: b, date: next),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('futureDay')), findsOneWidget);
    expect(find.byKey(const Key('allPresent')), findsNothing);
  });

  testWidgets('diary pages stay small in memory', (tester) async {
    final pages = int.parse(Platform.environment['DIARY_PAGES'] ?? '2');
    tester.view.physicalSize = const Size(2400, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final split = (await tester.runAsync(() => loadSplitUp('plumber')))!;
    final b = batch();
    final key = GlobalKey();
    final doc = pw.Document();
    var most = 0;
    for (var i = 0; i < pages; i++) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FittedBox(
              child: RepaintBoundary(
                key: key,
                child: DiaryPage(
                  batch: b,
                  monday: DateTime(2026, 8, 31 + 7 * i),
                  week: i + 1,
                  split: split,
                  traineeId: null,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.runAsync(() async {
        final box =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final ui.Image image = await box.toImage(pixelRatio: 2);
        final p = await PackedImage.of(image);
        if (p.length > most) most = p.length;
        doc.addPage(pw.Page(build: (_) => pw.Image(p)));
      });
    }
    // Unpacked, a page is about 9 MB.
    expect(most, lessThan(1000000));
    await tester.runAsync(() async {
      final pdf = await doc.save();
      expect(pdf.length, lessThan(1100000 * pages));
      if (Platform.environment['PAPER'] case final dir?) {
        File('$dir/diary.pdf').writeAsBytesSync(pdf);
        // ignore: avoid_print
        print('$pages pages: ${pdf.length} bytes, ${ProcessInfo.maxRss} rss');
      }
    });
  });
}
