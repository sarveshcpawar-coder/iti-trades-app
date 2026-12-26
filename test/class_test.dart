import 'package:flutter_test/flutter_test.dart';
import 'package:iti_trades/main.dart';
import 'package:iti_trades/models/account.dart';
import 'package:iti_trades/models/register.dart';
import 'package:iti_trades/models/split_up.dart';
import 'package:iti_trades/screens/register/diary_pdf.dart';
import 'package:iti_trades/services/cloud_store.dart';
import 'package:iti_trades/services/identity.dart';
import 'package:iti_trades/state/accounts.dart';
import 'package:iti_trades/state/app_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// An app on its own phone, all talking to the same online store. The phones
/// share the test's preferences, which are kept apart by account.
AppState phone(MemoryStore cloud) => AppState(
  accounts: Accounts(store: cloud, identity: PreviewIdentity()),
  // Tests sync when they say so.
  syncDelay: const Duration(days: 1),
);

Profile person(String uid, Role role, String first, String last) => Profile(
  uid: uid,
  role: role,
  first: first,
  last: last,
  iti: 'Govt ITI',
  phone: '9800000000',
  email: '$uid@gmail.com',
  trades: const ['plumber'],
);

final d1 = DateTime(2026, 9, 1), d2 = DateTime(2026, 9, 2);

Batch batch() =>
    Batch(
        id: 'b1',
        name: 'Plumber 2026-27',
        tradeId: 'plumber',
        start: d1,
        trainees: const [
          Trainee(id: 'a', name: 'ASHA PATIL'),
          Trainee(id: 'r', name: 'RAHUL MORE'),
        ],
      )
      ..markAllPresent(d1)
      ..markAllPresent(d2)
      ..setAbsent(d2, 'r', true)
      ..setAbsent(d1, 'a', true);

Future<(AppState, AppState)> linked(MemoryStore cloud) async {
  final teacher = phone(cloud);
  await teacher.signUp(person('t', Role.instructor, 'Ravi', 'Patil'));
  await teacher.addBatch(batch());
  await teacher.flush();
  final kid = phone(cloud);
  await kid.signUp(person('k', Role.trainee, 'Rahul', 'More'));
  expect(await kid.requestJoin(teacher.profile!.code), isNull);
  await teacher.refreshLinks();
  expect(
    await teacher.linkRequest(
      teacher.joinRequests.single,
      teacher.batches.single,
      traineeId: 'r',
    ),
    isNull,
  );
  await teacher.flush();
  await kid.refreshLinks();
  return (teacher, kid);
}

void main() {
  late MemoryStore cloud;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    cloud = MemoryStore();
  });

  group('linking', () {
    test('the trainee sees past attendance and only their own', () async {
      final (_, kid) = await linked(cloud);
      expect(kid.myJoin!.status, JoinStatus.linked);
      expect(kid.myJoin!.teacherName, 'Ravi Patil');
      final b = kid.myBatch!;
      expect(b.trainees.single.name, 'RAHUL MORE');
      expect(b.mark(d1, 'r'), 'P');
      expect(b.mark(d2, 'r'), 'A');
      // Asha's name and absence never leave the instructor's account.
      final shared = await cloud.get('teachers/t/shared/k');
      expect(shared!.data['json'], isNot(contains('ASHA')));
      expect(b.recordOf(d1)!.absent, isEmpty);
    });

    test('wrong code, and a code typed in small letters', () async {
      final teacher = phone(cloud);
      await teacher.signUp(person('t', Role.instructor, 'Ravi', 'Patil'));
      final kid = phone(cloud);
      await kid.signUp(person('k', Role.trainee, 'Rahul', 'More'));
      expect(await kid.requestJoin('WRONG1'), contains('No class'));
      expect(await kid.requestJoin('a/b'), contains('No class'));
      expect(
        await kid.requestJoin(' ${teacher.profile!.code.toLowerCase()} '),
        isNull,
      );
      expect(kid.myJoin!.status, JoinStatus.pending);
    });

    test('leave, holidays and new marks reach the trainee', () async {
      final (teacher, kid) = await linked(cloud);
      final b = teacher.batches.single;
      final d3 = DateTime(2026, 9, 3), d4 = DateTime(2026, 9, 4);
      b.edit(d3).status = InstructorStatus.ml;
      b.markAllPresent(d3);
      b.edit(d4)
        ..kind = DayKind.holiday
        ..holiday = 'दिवाळी';
      await teacher.saveRegister();
      await teacher.flush();
      await kid.refreshLinks();
      final mine = kid.myBatch!;
      final line = mine.diary(d3, const [], const {}, traineeId: 'r');
      expect(line.selfStudy, isTrue);
      expect(line.remark, 'हजर');
      expect(line.note, contains('on leave'));
      // What kind of leave is the instructor's own business.
      expect(mine.statusOf(d3), InstructorStatus.cl);
      expect(mine.offLabel(d4), 'दिवाळी');
    });

    test('no internet: the last copy stays, changes go later', () async {
      final (teacher, kid) = await linked(cloud);
      cloud.offline = true;
      expect(await kid.refreshLinks(), isFalse);
      expect(kid.offline, isTrue);
      expect(kid.myBatch, isNotNull);
      // Also after a restart.
      final again = phone(cloud);
      await again.load();
      expect(again.myBatch!.mark(d2, 'r'), 'A');

      teacher.batches.single.setAbsent(d1, 'r', true);
      await teacher.saveRegister();
      await teacher.flush();
      cloud.offline = false;
      await teacher.refreshLinks();
      expect(teacher.offline, isFalse);
      await kid.refreshLinks();
      expect(kid.myBatch!.mark(d1, 'r'), 'A');
    });

    test('unlink, leaving, and a removed name stop the sharing', () async {
      var (teacher, kid) = await linked(cloud);
      await teacher.unlink(
        teacher.batches.single,
        teacher.batches.single.trainees[1],
      );
      await kid.refreshLinks();
      expect(kid.myBatch, isNull);
      expect(kid.myJoin!.status, JoinStatus.declined);

      cloud = MemoryStore();
      SharedPreferences.setMockInitialValues({});
      (teacher, kid) = await linked(cloud);
      expect(await kid.leaveClass(), isNull);
      expect(cloud.paths.where((p) => p.startsWith('teachers/')), isEmpty);
      await teacher.refreshLinks();
      expect(teacher.batches.single.trainees[1].linked, isFalse);
      expect(cloud.paths.where((p) => p.contains('shared')), isEmpty);

      cloud = MemoryStore();
      SharedPreferences.setMockInitialValues({});
      (teacher, kid) = await linked(cloud);
      teacher.batches.single.setNames(['ASHA PATIL'], DateTime.now());
      await teacher.saveRegister();
      await teacher.flush();
      expect(cloud.paths.where((p) => p.contains('shared')), isEmpty);
    });

    test('a request taken back cannot be linked', () async {
      final teacher = phone(cloud);
      await teacher.signUp(person('t', Role.instructor, 'Ravi', 'Patil'));
      await teacher.addBatch(batch());
      final kid = phone(cloud);
      await kid.signUp(person('k', Role.trainee, 'Rahul', 'More'));
      await kid.requestJoin(teacher.profile!.code);
      await teacher.refreshLinks();
      final r = teacher.joinRequests.single;
      await kid.leaveClass();
      expect(
        await teacher.linkRequest(r, teacher.batches.single, traineeId: 'r'),
        contains('took the request back'),
      );
      expect(teacher.batches.single.trainees[1].linked, isFalse);
    });

    test('deleting an account leaves nothing of it online', () async {
      final (teacher, kid) = await linked(cloud);
      cloud.offline = true;
      expect(await kid.deleteAccount(), contains('could not be deleted'));
      expect(kid.profile, isNotNull);
      cloud.offline = false;
      expect(await kid.deleteAccount(), isNull);
      expect(cloud.paths.where((p) => p.contains('/k')), isEmpty);
      expect(kid.user, isNull);
      expect(await teacher.deleteAccount(), isNull);
      expect(cloud.paths, isEmpty);
    });
  });

  group("an instructor's phone and laptop", () {
    // Each device has its own saved data, so they are not logged in as two
    // AppStates at once here but keep their own notes in memory.
    Future<AppState> device() async {
      final s = phone(cloud);
      await s.signInWith((await s.accounts.find('t'))!);
      return s;
    }

    Future<AppState> first() async {
      final s = phone(cloud);
      await s.signUp(person('t', Role.instructor, 'Ravi', 'Patil'));
      await s.addBatch(batch());
      await s.flush();
      SharedPreferences.setMockInitialValues({});
      return s;
    }

    test('the register comes to the second device, and changes back', () async {
      final a = await first();
      final b = await device();
      expect(b.batches.single.mark(d2, 'r'), 'A');
      b.batches.single.setAbsent(d2, 'r', false);
      await b.saveRegister();
      await b.flush();
      final open = a.batches.single;
      await a.refreshLinks();
      // The same object: a screen that is open keeps working.
      expect(identical(a.batches.single, open), isTrue);
      expect(open.mark(d2, 'r'), 'P');
    });

    test('attendance taken on both without internet is all kept', () async {
      final a = await first();
      final b = await device();
      final d3 = DateTime(2026, 9, 3), d4 = DateTime(2026, 9, 4);
      a.batches.single.markAllPresent(d3);
      b.batches.single
        ..markAllPresent(d4)
        ..setAbsent(d4, 'a', true);
      await a.saveRegister();
      await a.flush();
      await b.saveRegister();
      await b.flush();
      await a.refreshLinks();
      for (final s in [a, b]) {
        expect(s.batches.single.mark(d3, 'a'), 'P');
        expect(s.batches.single.mark(d4, 'a'), 'A');
      }
    });

    test('a batch deleted on one goes from the other', () async {
      final a = await first();
      final b = await device();
      await b.removeBatch(b.batches.single);
      await b.flush();
      await a.refreshLinks();
      expect(a.batches, isEmpty);
      expect(cloud.paths.where((p) => p.contains('batches')), isEmpty);
    });
  });

  group('log out', () {
    test('everything is back at the next login, unseen by others', () async {
      final a = phone(cloud);
      await a.signUp(person('t', Role.instructor, 'Ravi', 'Patil'));
      await a.addBatch(batch());
      await a.saveScore('x', 80);
      await a.saveLabScore('lab', 70);
      await a.setCourseYear(2);
      a.watched('v', 50, 100);
      await a.store.buy(const []);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('preview_purchases', ['plumber_jumbo_y1']);
      cloud.offline = true; // even when it could not be saved online
      await a.signOut();
      cloud.offline = false;

      await a.signUp(person('o', Role.instructor, 'Other', 'One'));
      expect(a.batches, isEmpty);
      expect(a.bestScores, isEmpty);
      expect(a.labScores, isEmpty);
      expect(a.courseYear, 1);
      expect(a.entitlements.openCount('plumber', 1), 0);
      await a.saveScore('y', 10);
      await a.signOut();

      await a.signInWith((await a.accounts.find('t'))!);
      expect(a.batches.single.trainees, hasLength(2));
      expect(a.bestScores, {'x': 80});
      expect(a.labScores, {'lab': 70});
      expect(a.watchedPercent('v'), 50);
      expect(a.courseYear, 2);
      expect(a.entitlements.openCount('plumber', 1), 7);
    });

    test('and on another phone, with the best score of the two', () async {
      final a = phone(cloud);
      await a.signUp(person('k', Role.trainee, 'Rahul', 'More'));
      await a.saveScore('x', 80);
      await a.saveScore('y', 20);
      await a.signOut();
      SharedPreferences.setMockInitialValues({'test_best': '{"y": 60}'});
      final b = phone(cloud);
      await b.signInWith((await b.accounts.find('k'))!);
      expect(b.bestScores, {'x': 80, 'y': 60});
    });

    test('a register from before Google login is not lost', () async {
      SharedPreferences.setMockInitialValues({
        'profile_v1':
            '{"role":"instructor","first":"R","last":"P","dob":"1988-01-01",'
            '"phone":"9800000000"}',
        'register_v1':
            '[{"id":"b0","n":"Old","t":"plumber","s":"2026-09-01",'
            '"tr":[{"id":"a","n":"ASHA","ph":"9811111111"}],"d":{}}]',
      });
      final a = phone(cloud);
      await a.load();
      expect(a.user, isNull); // logs in again, with Google
      await a.signUp(person('t', Role.instructor, 'Ravi', 'Patil'));
      expect(a.batches.single.name, 'Old');
      expect(cloud.paths, contains('users/t/batches/b0'));
    });

    test('one unreadable batch does not take the others with it', () async {
      final a = phone(cloud);
      await a.signUp(person('t', Role.instructor, 'Ravi', 'Patil'));
      await a.addBatch(batch());
      await a.flush();
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('register_v1_t')!;
      await prefs.setString(
        'register_v1_t',
        '[{"id":"bad"},${raw.substring(1)}',
      );
      final b = phone(cloud);
      await b.load();
      expect(b.batches.single.id, 'b1');
      // And one that is unreadable here comes back from the online copy.
      await prefs.setString('register_v1_t', '[{"id":"b1"}]');
      final c = phone(cloud);
      await c.load();
      expect(c.batches.single.mark(d2, 'r'), 'A');
    });
  });

  group('register rules', () {
    test('a corrected name keeps attendance and link, if they say so', () {
      final b = batch();
      b.trainees[1] = b.trainees[1].withUid('k');
      final names = ['ASHA PATIL', 'RAHUL MORAY', 'NEW ONE'];
      final maybe = b.maybeRenamed(names);
      expect(maybe.keys, [1]);
      b.setNames(names, DateTime(2026, 9, 3), renamed: maybe);
      expect(b.trainees[1].id, 'r');
      expect(b.trainees[1].uid, 'k');
      expect(b.mark(d2, 'r'), 'A');
      // Said to be someone else: starts clean.
      final c = batch();
      c.setNames(names, DateTime(2026, 9, 3));
      expect(c.trainees[1].id, isNot('r'));
      expect(c.mark(d2, c.trainees[1].id), isNull);
    });

    test('someone who joins later counts from that day', () {
      final b = batch();
      b.setNames([
        'ASHA PATIL',
        'RAHUL MORE',
        'SIMA SHAIKH',
      ], DateTime(2026, 9, 3, 10));
      final s = b.trainees[2].id;
      final d3 = DateTime(2026, 9, 3);
      b.markAllPresent(d3);
      expect(b.tally(s, b.start, d3).days, 1);
      expect(b.count(d1, 'P'), 1);
      // Unless the instructor marks an earlier day.
      b.setAbsent(d2, s, false);
      expect(b.tally(s, b.start, d3).days, 2);
      expect(Batch.fromJson(b.toJson()).mark(d1, s), isNull);
    });

    test('nobody has to be confirmed when names only move', () {
      expect(batch().maybeRenamed(['RAHUL MORE', 'ASHA PATIL']), isEmpty);
    });

    test('a two-year diary runs to the last lesson', () {
      final map = batch().splitMap(480);
      expect(map, hasLength(480));
    });

    test('a day not marked yet is neither present nor absent', () {
      final b = batch();
      final d = DateTime(2026, 9, 3);
      expect(b.diary(d, const [], const {}, traineeId: 'r').remark, '');
    });

    test('diary PDF weeks', () {
      final b = batch(); // starts on a Tuesday
      expect(diaryWeeks(b, b.start, DateTime(2026, 9, 14)), [
        DateTime(2026, 8, 31),
        DateTime(2026, 9, 7),
        DateTime(2026, 9, 14),
      ]);
    });
  });

  testWidgets('screens: request, link, then the trainee opens them', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    Future<void> tap(String key) async {
      final f = find.byKey(Key(key));
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    await tester.runAsync(() => loadSplitUp('plumber'));
    final teacher = phone(cloud);
    await teacher.load();
    await teacher.signUp(person('t', Role.instructor, 'Ravi', 'Patil'));
    final today = dateOnly(DateTime.now());
    final start = DateTime(today.year, today.month, today.day - 6);
    final b = Batch(
      id: 'b1',
      name: 'Plumber 2026-27',
      tradeId: 'plumber',
      start: start,
      trainees: const [Trainee(id: 'r', name: 'RAHUL MORE')],
    );
    b.edit(today).kind = DayKind.working;
    b.setAbsent(today, 'r', true);
    await teacher.addBatch(b);
    await teacher.flush();

    final kid = phone(cloud);
    await kid.load();
    await kid.signUp(person('k', Role.trainee, 'Rahul', 'More'));
    await tester.pumpWidget(KaushalyaApp(state: kid));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('joinCode')),
      teacher.profile!.code,
    );
    await tap('sendJoin');
    expect(find.text('Request sent'), findsOneWidget);
    expect(find.textContaining('Ravi Patil'), findsOneWidget);

    await teacher.refreshLinks();
    await tester.pumpWidget(KaushalyaApp(key: UniqueKey(), state: teacher));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.fact_check_rounded));
    await tester.pumpAndSettle();
    expect(find.textContaining('1 waiting to join'), findsOneWidget);
    await tap('openRequests');
    expect(find.text('RAHUL MORE  ★ matches'), findsOneWidget);
    await tap('link_9800000000');
    expect(find.text('LINKED (1)'), findsOneWidget);

    await kid.refreshLinks();
    await tester.pumpWidget(KaushalyaApp(key: UniqueKey(), state: kid));
    await tester.pumpAndSettle();
    expect(find.text('My class · Ravi Patil'), findsOneWidget);
    await tap('myAttendance');
    expect(find.text('Absent'), findsWidgets);
    expect(
      tester.widget<Text>(find.byKey(const Key('aboutDay'))).data,
      'Absent',
    );
    await tap('back');
    await tap('myDiaryTile');
    expect(find.text('My daily diary'), findsOneWidget);
    expect(find.byKey(const Key('traineeDiary')), findsNothing);
    await tap('range_all');
    expect(find.text('Absent'), findsOneWidget);
    await tap('diaryPdf');
    await tester.tap(find.byKey(const Key('pdfMonth')));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Making the PDF'), findsOneWidget);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(seconds: 1)),
    );
    // A short month can finish within that second; cancel only if still busy.
    await tester.pump();
    final cancel = find.byKey(const Key('pdfCancel'));
    if (cancel.evaluate().isNotEmpty) {
      await tester.tap(cancel, warnIfMissed: false);
    }
    await tester.pumpAndSettle();
    expect(cancel, findsNothing);
    await teacher.flush();
  });
}
