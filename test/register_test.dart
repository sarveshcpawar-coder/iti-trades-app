import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:iti_trades/models/register.dart';

Batch batch() => Batch(
  id: 'b',
  name: 'Plumber 2026-27',
  tradeId: 'plumber',
  start: DateTime(2026, 9, 1),
  trainees: const [
    Trainee(id: 'a', name: 'A'),
    Trainee(id: 'b', name: 'B'),
  ],
);

const split = [
  SplitDay(week: 1, practical: 'P1', theory: 'T1'),
  SplitDay(week: 1, practical: 'P2', theory: 'T2'),
  SplitDay(week: 1, practical: 'P3', theory: 'T3'),
];

void main() {
  test('Sundays and 2nd / 4th Saturdays are off by default', () {
    final b = batch();
    expect(b.kindOf(DateTime(2026, 9, 6)), DayKind.off); // Sunday
    expect(b.kindOf(DateTime(2026, 9, 12)), DayKind.off); // 2nd Sat
    expect(b.offLabel(DateTime(2026, 9, 12)), 'दुसरा शनिवार');
    expect(b.kindOf(DateTime(2026, 9, 5)), DayKind.working); // 1st Sat
    expect(b.kindOf(DateTime(2026, 9, 26)), DayKind.off); // 4th Sat
    expect(b.kindOf(DateTime(2026, 9, 7)), DayKind.working);
  });

  test('all present, then a few absent: % = P / (P + A)', () {
    final b = batch();
    for (var d = 1; d <= 5; d++) {
      b.markAllPresent(DateTime(2026, 9, d));
    }
    b.setAbsent(DateTime(2026, 9, 2), 'a', true);
    final t = b.monthTally('a', 2026, 9);
    expect((t.present, t.absent, t.days), (4, 1, 5));
    expect(t.percent, 80);
    expect(b.monthTally('b', 2026, 9).percent, 100);
  });

  test('holidays are not counted even if marked before', () {
    final b = batch()..markAllPresent(DateTime(2026, 9, 2));
    b.edit(DateTime(2026, 9, 2))
      ..kind = DayKind.holiday
      ..holiday = 'गणेश चतुर्थी';
    expect(b.monthTally('a', 2026, 9).days, 0);
    expect(b.offLabel(DateTime(2026, 9, 2)), 'गणेश चतुर्थी');
  });

  test('instructor leave does not stop attendance', () {
    final b = batch();
    b.edit(DateTime(2026, 9, 3)).status = InstructorStatus.cl;
    b.markAllPresent(DateTime(2026, 9, 3));
    expect(b.monthTally('a', 2026, 9).present, 1);
  });

  test('months carry forward', () {
    final b = batch()
      ..markAllPresent(DateTime(2026, 9, 1))
      ..setAbsent(DateTime(2026, 10, 1), 'a', true);
    expect(b.monthTally('a', 2026, 10).percent, 0);
    expect(b.carriedTally('a', 2026, 10).percent, 50);
  });

  test('H1 and H2: total is the average, 80% needed in each half', () {
    final b = batch()
      ..h1 = DateSpan(DateTime(2026, 9, 1), DateTime(2026, 9, 30))
      ..h2 = DateSpan(DateTime(2026, 10, 1), DateTime(2026, 10, 31));
    // H1: 9 of 10 present (90%). H2: 3 of 4 present (75%).
    final h1Days = [1, 2, 3, 4, 5, 7, 8, 9, 10, 11];
    for (final d in h1Days) {
      b.markAllPresent(DateTime(2026, 9, d));
    }
    b.setAbsent(DateTime(2026, 9, 7), 'a', true);
    for (final d in [1, 2, 5, 6]) {
      b.markAllPresent(DateTime(2026, 10, d));
    }
    b.setAbsent(DateTime(2026, 10, 6), 'a', true);
    expect(b.halfTally('a', b.h1)!.percent, 90);
    expect(b.halfTally('a', b.h2)!.percent, 75);
    expect(b.totalPercent('a'), 82.5);
    expect(b.isShort('a'), isTrue); // H2 below 80 even though total is 82.5
    expect(b.isShort('b'), isFalse);
  });

  test(
    'split-up moves on only on working days with the instructor present',
    () {
      final b = batch(); // 1 Sep 2026 is a Tuesday
      b.edit(DateTime(2026, 9, 2)).status = InstructorStatus.od;
      final map = b.splitMap(split.length);
      expect(map[isoDate(DateTime(2026, 9, 1))], 0);
      expect(map[isoDate(DateTime(2026, 9, 2))], isNull);
      expect(map[isoDate(DateTime(2026, 9, 3))], 1);
      final l = b.diary(DateTime(2026, 9, 3), split, map);
      expect((l.theory, l.practical, l.splitDay), ('T2', 'P2', 2));
    },
  );

  test('trainee diary: absent, self study, holiday', () {
    final b = batch()..setAbsent(DateTime(2026, 9, 1), 'a', true);
    b.edit(DateTime(2026, 9, 2)).status = InstructorStatus.el;
    final map = b.splitMap(split.length);
    expect(
      b.diary(DateTime(2026, 9, 1), split, map, traineeId: 'a').remark,
      'गैरहजर (Absent)',
    );
    expect(
      b.diary(DateTime(2026, 9, 1), split, map, traineeId: 'b').theory,
      'T1',
    );
    expect(
      b.diary(DateTime(2026, 9, 2), split, map, traineeId: 'a').selfStudy,
      isTrue,
    );
    expect(
      b.diary(DateTime(2026, 9, 6), split, map, traineeId: 'a').remark,
      'रविवार',
    );
  });

  test('comp off balance', () {
    final b = batch();
    b.edit(DateTime(2026, 9, 6)).status = InstructorStatus.workedHoliday;
    b.edit(DateTime(2026, 9, 13)).status = InstructorStatus.workedHoliday;
    b.edit(DateTime(2026, 9, 8)).status = InstructorStatus.compOff;
    expect(b.compOffBalance, 1);
  });

  test('saves and loads', () {
    final b = batch()
      ..h1 = DateSpan(DateTime(2026, 9, 1), DateTime(2027, 1, 31))
      ..setAbsent(DateTime(2026, 9, 1), 'a', true);
    b.edit(DateTime(2026, 9, 2)).otherWork = 'Stores';
    final c = Batch.fromJson(jsonDecode(jsonEncode(b.toJson())) as Map);
    expect(c.mark(DateTime(2026, 9, 1), 'a'), 'A');
    expect(c.recordOf(DateTime(2026, 9, 2))!.otherWork, 'Stores');
    expect(c.h1!.to, DateTime(2027, 1, 31));
    expect(c.trainees.length, 2);
  });
}
