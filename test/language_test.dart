import 'package:flutter_test/flutter_test.dart';
import 'package:iti_trades/l10n/marathi.dart';
import 'package:iti_trades/l10n/tr.dart';
import 'package:iti_trades/main.dart';
import 'package:iti_trades/state/app_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('every Marathi line has a place for each number', () {
    int holes(String s) => '#'.allMatches(s).length;
    for (final e in marathi.entries) {
      expect(holes(e.value), holes(e.key), reason: e.key);
    }
  });

  test('numbers, joined parts, names and lines', () {
    expect(toMarathi('12 of 75 answered'), '12 / 75 उत्तरे दिली');
    expect(
      toMarathi('Fitter · Lesson plans · 1st year'),
      'Fitter · पाठ नियोजन · पहिले वर्ष',
    );
    expect(toMarathi('Welcome, Rahul'), 'स्वागत, Rahul');
    expect(toMarathi('Fitter videos'), 'Fitter व्हिडिओ');
    expect(toMarathi('Something new'), 'Something new');
    expect(toMarathi('RAHUL · MORE'), 'RAHUL · MORE');
  });

  testWidgets('switch on the login page, kept after a restart', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.load();
    await tester.pumpWidget(KaushalyaApp(state: state));
    await tester.pumpAndSettle();
    expect(find.text('Continue with Google'), findsOneWidget);
    await tester.tap(find.byKey(const Key('language')));
    await tester.pumpAndSettle();
    expect(find.text('Google ने पुढे जा'), findsOneWidget);

    final again = AppState();
    await again.load();
    expect(again.marathiMenus, isTrue);
    await tester.tap(find.byKey(const Key('language')));
    await tester.pumpAndSettle();
    expect(find.text('Continue with Google'), findsOneWidget);
  });
}
