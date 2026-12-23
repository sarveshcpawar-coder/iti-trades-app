import 'package:flutter_test/flutter_test.dart';
import 'package:iti_trades/main.dart';
import 'package:iti_trades/models/register.dart';
import 'package:iti_trades/models/split_up.dart';
import 'package:iti_trades/state/app_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> start(WidgetTester tester, Size size, double dpr) async {
  tester.view.physicalSize = size * dpr;
  tester.view.devicePixelRatio = dpr;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({
    'user_name': 'Ravi Patil',
    'user_phone': '9876543210',
    'user_role': 'instructor',
  });
  final state = AppState();
  await state.load();
  await tester.pumpWidget(KaushalyaApp(state: state));
  await tester.pumpAndSettle();
  return state;
}

Future<void> tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

void main() {
  for (final (name, size, dpr) in [
    ('phone', const Size(392, 850), 2.75),
    ('laptop', const Size(1366, 768), 1.5),
  ]) {
    testWidgets('$name: create batch, mark attendance, open sheets', (
      tester,
    ) async {
      final state = await start(tester, size, dpr);
      await tester.tap(find.byIcon(Icons.fact_check_rounded));
      await tester.pumpAndSettle();
      await tap(tester, find.byKey(const Key('createBatch')));
      await tester.enterText(
        find.byKey(const Key('batchName')),
        'Plumber 2026-27',
      );
      await tester.enterText(
        find.byKey(const Key('traineeNames')),
        'Asha Patil\nRahul More\nSima Shaikh',
      );
      await tap(tester, find.byKey(const Key('saveBatch')));
      final b = state.batches.single;
      expect(b.trainees.length, 3);

      // Mark a known working day: all present, then one absent.
      final day = DateTime.now();
      await tap(tester, find.byKey(const Key('markToday')));
      if (b.kindOf(day) != DayKind.working) {
        await tap(tester, find.byKey(const Key('kind_working')));
      }
      await tap(tester, find.byKey(const Key('allPresent')));
      await tap(tester, find.byKey(Key('mark_${b.trainees[1].id}')));
      expect(b.mark(dateOnly(day), b.trainees[1].id), 'A');
      expect(b.mark(dateOnly(day), b.trainees[0].id), 'P');
      expect(find.text('P 2 · A 1'), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      await tap(tester, find.byKey(const Key('openMonth')));
      expect(find.text('RAHUL MORE'), findsOneWidget);
      // Mark straight on the monthly sheet: tap a cell to switch P/A.
      final cell = find.byKey(Key('cell_${day.day}_${b.trainees[0].id}'));
      await tap(tester, cell);
      expect(b.mark(dateOnly(day), b.trainees[0].id), 'A');
      await tap(tester, cell);
      expect(b.mark(dateOnly(day), b.trainees[0].id), 'P');
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      await tap(tester, find.byKey(const Key('openSummary')));
      expect(find.textContaining('H1 / H2 ATTENDANCE'), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      await tester.runAsync(() => loadSplitUp('plumber'));
      await tap(tester, find.byKey(const Key('openDiary')));
      await tester.pumpAndSettle();
      // The paper form on a laptop, a card for each day on a phone.
      expect(
        find.textContaining('Split-up'),
        name == 'laptop' ? findsWidgets : findsNothing,
      );
      expect(
        find.byKey(Key('diaryDay_${isoDate(day)}')),
        day.weekday == DateTime.sunday ? findsNothing : findsOneWidget,
      );

      // Saved and reloaded.
      final again = AppState();
      await again.load();
      expect(again.batches.single.mark(dateOnly(day), b.trainees[1].id), 'A');
    });
  }
}
