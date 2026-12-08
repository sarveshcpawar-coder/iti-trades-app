import 'package:flutter_test/flutter_test.dart';
import 'package:iti_trades/main.dart';
import 'package:iti_trades/state/app_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> startApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.6;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final state = AppState();
  await state.load();
  await tester.pumpWidget(ItiTradesApp(state: state));
  await tester.pumpAndSettle();
  return state;
}

void main() {
  testWidgets('sign-in checks name and phone', (tester) async {
    await startApp(tester);
    await tester.tap(find.text('Continue'));
    await tester.pump();
    expect(find.text('Please enter your name'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('name')), 'Sarvesh');
    await tester.enterText(find.byKey(const Key('phone')), '12345');
    await tester.tap(find.text('Continue'));
    await tester.pump();
    expect(find.text('Please enter a 10-digit mobile number'), findsOneWidget);
  });

  testWidgets('instructor: catalogue → trade → buy Jumbo → unlocked', (
    tester,
  ) async {
    final state = await startApp(tester);
    await tester.enterText(find.byKey(const Key('name')), 'Sarvesh');
    await tester.enterText(find.byKey(const Key('phone')), '9876543210');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('All trades'), findsOneWidget);
    expect(find.text('Plumber'), findsOneWidget);
    expect(find.text('Coming soon'), findsWidgets);

    await tester.tap(find.text('Employability Skills'));
    await tester.pumpAndSettle();
    // Two-year subject: defaults to both years at ₹2,499.
    expect(find.byKey(const Key('jumboPrice')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('jumboPrice'))).data,
      '₹2,499',
    );

    await tester.tap(find.text('1st year'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const Key('jumboPrice'))).data,
      '₹1,499',
    );

    await tester.ensureVisible(find.byKey(const Key('buyJumbo')));
    await tester.tap(find.byKey(const Key('buyJumbo')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirmBuy')));
    await tester.pumpAndSettle();

    expect(find.text('You own this'), findsOneWidget);
    expect(state.entitlements.openCount('employability', 1), 4);
    expect(state.entitlements.openCount('employability', 2), 0);

    // Opening a module shows year 1 unlocked, year 2 locked.
    await tester.ensureVisible(find.byKey(const Key('module_documents')));
    await tester.tap(find.byKey(const Key('module_documents')));
    await tester.pumpAndSettle();
    expect(find.text('Coming in the next update'), findsOneWidget);
    expect(find.text('Locked. Tap to buy.'), findsOneWidget);
  });

  testWidgets('trainee sees the trainee home', (tester) async {
    await startApp(tester);
    await tester.tap(find.text('Trainee'));
    await tester.enterText(find.byKey(const Key('name')), 'Ravi');
    await tester.enterText(find.byKey(const Key('phone')), '9876543210');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('My practice'), findsOneWidget);
    expect(find.text('Question bank'), findsOneWidget);
  });

  testWidgets('My library lists unlocked modules; sign out works', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'user_name': 'Sarvesh Pawar',
      'user_phone': '9876543210',
      'user_role': 'instructor',
      'preview_purchases': ['plumber_documents_y1'],
    });
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);
    final state = AppState();
    await state.load();
    await tester.pumpWidget(ItiTradesApp(state: state));
    await tester.pumpAndSettle();
    expect(find.textContaining('Sarvesh'), findsWidgets);
    await tester.tap(find.text('My library'));
    await tester.pumpAndSettle();
    expect(find.text('Documents'), findsOneWidget);
    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Continue'), findsOneWidget);
  });

  testWidgets('purchases survive a restart', (tester) async {
    SharedPreferences.setMockInitialValues({
      'user_name': 'Sarvesh',
      'user_phone': '9876543210',
      'user_role': 'instructor',
      'preview_purchases': ['plumber_jumbo_y1'],
    });
    final state = AppState();
    await state.load();
    expect(state.user?.name, 'Sarvesh');
    expect(state.entitlements.openCount('plumber', 1), 4);
  });
}
