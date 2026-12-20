import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:iti_trades/main.dart';
import 'package:iti_trades/models/account.dart';
import 'package:iti_trades/models/register.dart';
import 'package:iti_trades/state/app_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Profile person(
  Role role,
  String phone,
  String first,
  String last, {
  String middle = '',
}) => Profile(
  role: role,
  first: first,
  middle: middle,
  last: last,
  iti: 'Govt ITI',
  dob: DateTime(2006, 5, 1),
  phone: phone,
);

void main() {
  group('sign-up rules', () {
    String? check({
      String first = 'Rahul',
      String last = 'More',
      String iti = 'Govt ITI',
      DateTime? dob,
      String phone = '9876543210',
      String email = '',
    }) => checkSignUp(
      first: first,
      last: last,
      iti: iti,
      dob: dob ?? DateTime(2006, 1, 1),
      phone: phone,
      email: email,
      today: DateTime(2026, 12, 12),
    );

    test('needs first, last, ITI, date of birth and a mobile', () {
      expect(check(), isNull);
      expect(check(first: ' '), contains('first name'));
      expect(check(last: ''), contains('last name'));
      expect(check(iti: ''), contains('ITI'));
      expect(check(dob: DateTime(2020, 1, 1)), contains('date of birth'));
      expect(check(phone: '12345'), contains('mobile'));
      expect(check(phone: '5876543210'), contains('mobile'));
    });
    test('Gmail is optional but must look right if given', () {
      expect(check(email: 'rahul@gmail.com'), isNull);
      expect(check(email: 'rahul@'), contains('email'));
    });
    test('cleans typed numbers', () {
      expect(cleanPhone('+91 98765 43210'), '9876543210');
      expect(cleanPhone('09876543210'), '9876543210');
    });
    test('class codes are 6 easy characters', () {
      final c = newClassCode(Random(1));
      expect(c, hasLength(6));
      expect(RegExp(r'[01OIL]').hasMatch(c.substring(1)), isFalse);
    });
    test('suggests the register name that matches the sign-up name', () {
      final p = person(
        Role.trainee,
        '9000000001',
        'Rahul',
        'More',
        middle: 'Suresh',
      );
      expect(bestMatch(['ASHA PATIL', 'MORE RAHUL S', 'SIMA SHAIKH'], p), 1);
      expect(bestMatch(['ASHA PATIL'], p), -1);
    });
    test('Marathi name shows in brackets', () {
      final p = Profile(
        role: Role.trainee,
        first: 'Rahul',
        last: 'More',
        nameMr: 'राहुल मोरे',
        iti: 'x',
        dob: DateTime(2006),
        phone: '9000000001',
      );
      expect(p.nameWithMr, 'Rahul More (राहुल मोरे)');
      expect(Profile.fromJson(p.toJson()).nameWithMr, p.nameWithMr);
    });
  });

  test(
    'trainee joins, instructor links to an existing name, then unlinks',
    () async {
      SharedPreferences.setMockInitialValues({});
      // Instructor signs up and makes a batch with names typed by hand.
      final teacher = AppState();
      await teacher.load();
      await teacher.signUp(
        person(Role.instructor, '9800000000', 'Ravi', 'Patil'),
      );
      final code = teacher.profile!.code;
      final day = DateTime(2026, 9, 1);
      final b = Batch(
        id: 'b1',
        name: 'Plumber 2026-27',
        tradeId: 'plumber',
        institute: '',
        start: day,
        splitStartDay: 1,
        trainees: const [
          Trainee(id: 'a', name: 'ASHA PATIL'),
          Trainee(id: 'r', name: 'RAHUL MORE'),
        ],
      );
      await teacher.addBatch(b);
      b.markAllPresent(day);
      b.setAbsent(DateTime(2026, 9, 2), 'r', true);
      b.markAllPresent(DateTime(2026, 9, 2));
      b.setAbsent(DateTime(2026, 9, 2), 'r', true);
      await teacher.saveRegister();
      await teacher.signOut();

      // Trainee signs up on their phone and enters the code.
      final kid = AppState();
      await kid.load();
      await kid.signUp(person(Role.trainee, '9811111111', 'Rahul', 'More'));
      expect(await kid.requestJoin('WRONG1'), contains('No class'));
      expect(await kid.requestJoin(code.toLowerCase()), isNull);
      expect(kid.myJoin!.status, JoinStatus.pending);
      await kid.signOut();

      // Instructor sees the request and links it to RAHUL MORE.
      final t2 = AppState();
      await t2.load();
      await t2.signInWith((await t2.accounts.find('9800000000'))!);
      expect(t2.joinRequests.single.trainee.fullName, 'Rahul More');
      await t2.linkRequest(
        t2.joinRequests.single,
        t2.batches.single,
        traineeId: 'r',
      );
      expect(t2.batches.single.trainees[1].phone, '9811111111');
      await t2.signOut();

      // Trainee now sees their past attendance.
      final k2 = AppState();
      await k2.load();
      await k2.signInWith((await k2.accounts.find('9811111111'))!);
      expect(k2.myJoin!.status, JoinStatus.linked);
      final tally = k2.myBatch!.tally(
        k2.myJoin!.traineeId,
        day,
        day.add(const Duration(days: 5)),
      );
      expect((tally.present, tally.absent), (1, 1));
      await k2.signOut();

      // Unlink: the trainee no longer sees the batch.
      final t3 = AppState();
      await t3.load();
      await t3.signInWith((await t3.accounts.find('9800000000'))!);
      await t3.unlink(t3.batches.single, t3.batches.single.trainees[1]);
      expect(t3.batches.single.trainees[1].linked, isFalse);
      await t3.signOut();
      final k3 = AppState();
      await k3.load();
      await k3.signInWith((await k3.accounts.find('9811111111'))!);
      expect(k3.myBatch, isNull);
    },
  );

  testWidgets('instructor links a request from the join requests screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1366, 768) * 1.5;
    tester.view.devicePixelRatio = 1.5;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final kid = AppState();
    await kid.load();
    final teacher = AppState();
    await teacher.load();
    await tester.runAsync(() async {
      await teacher.signUp(
        person(
          Role.instructor,
          '9800000000',
          'Ravi',
          'Patil',
        ).copyWith(trades: ['plumber']),
      );
      await teacher.addBatch(
        Batch(
          id: 'b1',
          name: 'Plumber 2026-27',
          tradeId: 'plumber',
          institute: '',
          start: DateTime(2026, 9, 1),
          splitStartDay: 1,
          trainees: const [
            Trainee(id: 'a', name: 'ASHA PATIL'),
            Trainee(id: 's', name: 'SIMA SHAIKH'),
          ],
        ),
      );
      await kid.signUp(person(Role.trainee, '9822222222', 'Sima', 'Shaikh'));
      await kid.requestJoin(teacher.profile!.code);
      await teacher.refreshLinks();
    });
    await tester.pumpWidget(KaushalyaApp(state: teacher));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.fact_check_rounded));
    await tester.pumpAndSettle();
    expect(find.textContaining('1 waiting to join'), findsOneWidget);
    await tester.tap(find.byKey(const Key('openRequests')));
    await tester.pumpAndSettle();
    expect(find.text('SIMA SHAIKH  ★ matches'), findsOneWidget);
    await tester.tap(find.byKey(const Key('link_9822222222')));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
    expect(teacher.batches.single.trainees[1].phone, '9822222222');
    expect(find.text('LINKED (1)'), findsOneWidget);
  });
}
