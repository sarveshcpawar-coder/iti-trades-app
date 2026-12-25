import 'package:flutter_test/flutter_test.dart';
import 'package:iti_trades/main.dart';
import 'package:iti_trades/models/register.dart';
import 'package:iti_trades/services/reminders.dart';
import 'package:iti_trades/state/app_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeReminders implements Reminders {
  bool allow = true;
  List<DateTime>? planned;

  @override
  Future<bool> ask() async => allow;

  @override
  Future<void> plan(List<DateTime> times) async => planned = times;
}

Future<(AppState, FakeReminders)> start({String role = 'instructor'}) async {
  SharedPreferences.setMockInitialValues({
    'user_name': 'Ravi Patil',
    'user_phone': '9876543210',
    'user_role': role,
  });
  final reminders = FakeReminders();
  final state = AppState(reminders: reminders);
  await state.load();
  return (state, reminders);
}

Batch batch() => Batch(
  id: 'b',
  name: 'Plumber',
  tradeId: 'plumber',
  start: DateTime(2026, 12),
  trainees: [const Trainee(id: 't', name: 'Asha')],
);

void main() {
  // Wed 2 Dec 2026, 9 AM. Sat 12 is the second Saturday.
  final now = DateTime(2026, 12, 2, 9);

  test('only working days that are not marked, and not on leave', () async {
    final (state, _) = await start();
    final b = batch();
    state.batches.add(b);
    expect(state.reminderTimes(now), isEmpty, reason: 'off until turned on');

    await state.setRemindAt(10 * 60 + 30);
    List<int> days() => [
      for (final t in state.reminderTimes(now, days: 12)) t.day,
    ];
    expect(state.reminderTimes(now).first, DateTime(2026, 12, 2, 10, 30));
    expect(days(), [2, 3, 4, 5, 7, 8, 9, 10, 11]);

    b.edit(DateTime(2026, 12, 2)).marked = true;
    b.edit(DateTime(2026, 12, 3)).status = InstructorStatus.cl;
    b.edit(DateTime(2026, 12, 4)).kind = DayKind.holiday;
    b.edit(DateTime(2026, 12, 6)).kind = DayKind.working;
    expect(days(), [5, 6, 7, 8, 9, 10, 11]);

    // A second class still to mark brings the day back.
    state.batches.add(batch());
    expect(days().first, 2);
    // Too late for today.
    expect(state.reminderTimes(DateTime(2026, 12, 2, 11)).first.day, 3);
  });

  test('kept after a restart, and gone after log out', () async {
    final (state, reminders) = await start();
    state.batches.add(batch()..start = DateTime(2020));
    await state.saveRegister();
    await state.setRemindAt(600);
    expect(reminders.planned, isNotEmpty);

    final again = AppState(reminders: reminders);
    await again.load();
    expect(again.remindAt, 600);

    await again.signOut();
    expect(reminders.planned, isEmpty);
  });

  testWidgets('turn it on and off in Profile', (tester) async {
    tester.view.physicalSize = const Size(360, 780) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final (state, reminders) = await start();
    await tester.pumpWidget(KaushalyaApp(state: state));
    await tester.pumpAndSettle();
    state.showTab(4);
    await tester.pumpAndSettle();
    final row = find.byKey(const Key('reminder'));
    await tester.scrollUntilVisible(
      row,
      200,
      scrollable: find.byType(Scrollable).first,
    );

    Future<void> choose() async {
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      await tester.tap(row);
      await tester.pumpAndSettle();
    }

    reminders.allow = false;
    await choose();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(state.remindAt, isNull);
    expect(find.textContaining('not allowed'), findsOneWidget);

    reminders.allow = true;
    await choose();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(state.remindAt, 600);
    expect(find.text('10:00 AM'), findsOneWidget);

    await choose();
    await tester.tap(find.byKey(const Key('reminderOff')));
    await tester.pumpAndSettle();
    expect(state.remindAt, isNull);
  });
}
