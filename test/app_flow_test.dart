import 'package:flutter_test/flutter_test.dart';
import 'package:iti_trades/main.dart';
import 'package:iti_trades/models/catalog.dart';
import 'package:iti_trades/services/cloud_store.dart';
import 'package:iti_trades/services/identity.dart';
import 'package:iti_trades/state/accounts.dart';
import 'package:iti_trades/state/app_state.dart';
import 'package:iti_trades/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> startApp(
  WidgetTester tester, [
  Map<String, Object> prefs = const {},
  Accounts? accounts,
]) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(prefs);
  final state = AppState(accounts: accounts);
  await state.load();
  await tester.pumpWidget(KaushalyaApp(state: state));
  await tester.pumpAndSettle();
  return state;
}

Future<void> signIn(WidgetTester tester, {bool trainee = false}) async {
  await tapKey(tester, 'google');
  // A new account: the details form, once.
  await tapKey(tester, trainee ? 'signup_trainee' : 'signup_instructor');
  await tester.enterText(find.byKey(const Key('first')), 'sarvesh');
  await tester.enterText(find.byKey(const Key('last')), 'pawar');
  await tester.enterText(find.byKey(const Key('iti')), 'Govt ITI');
  await tester.enterText(find.byKey(const Key('phone')), '+91 98765 43210');
  await tapKey(tester, 'createAccount');
  // Then the trade.
  await tapKey(tester, 'pick_plumber');
  if (!trainee) await tapKey(tester, 'pick_fitter');
  await tapKey(tester, 'saveTrades');
}

String textOf(WidgetTester tester, String key) => tester
    .widget<Text>(
      find.descendant(of: find.byKey(Key(key)), matching: find.byType(Text)),
    )
    .data!;

Future<void> tapKey(WidgetTester tester, String key) async {
  await tester.ensureVisible(find.byKey(Key(key), skipOffstage: false));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key(key), skipOffstage: false));
  await tester.pumpAndSettle();
}

const signedIn = <String, Object>{
  'user_name': 'Sarvesh Pawar',
  'user_phone': '9876543210',
  'user_role': 'instructor',
};

void main() {
  testWidgets('welcome shows the name and the not-government line', (
    tester,
  ) async {
    await startApp(tester);
    expect(find.text(K.name), findsWidgets);
    expect(find.text(K.notGovt), findsOneWidget);
  });

  testWidgets('going back from Google, or no internet, stays on welcome', (
    tester,
  ) async {
    final me = PreviewIdentity(null);
    final cloud = MemoryStore();
    await startApp(tester, const {}, Accounts(store: cloud, identity: me));
    await tapKey(tester, 'google');
    expect(find.byKey(const Key('google')), findsOneWidget);
    expect(find.textContaining('did not work'), findsNothing);

    me.who = const SignedIn(uid: 'u1', email: 'a@gmail.com');
    cloud.offline = true;
    await tapKey(tester, 'google');
    expect(find.textContaining('Login did not work'), findsOneWidget);
  });

  testWidgets('the details form checks what is needed', (tester) async {
    final cloud = MemoryStore();
    final state = await startApp(
      tester,
      const {},
      Accounts(
        store: cloud,
        identity: PreviewIdentity(
          const SignedIn(
            uid: 'u1',
            email: 'rahul@gmail.com',
            name: 'Rahul Suresh More',
          ),
        ),
      ),
    );
    await tapKey(tester, 'google');
    expect(find.textContaining('rahul@gmail.com'), findsOneWidget);
    // Filled in from Google, to correct if needed.
    expect(find.text('Suresh'), findsOneWidget);
    expect(find.textContaining('birth'), findsNothing);
    // Instructor or trainee must be chosen; it is not guessed.
    await tapKey(tester, 'createAccount');
    expect(find.text('Please choose Instructor or Trainee'), findsOneWidget);
    await tapKey(tester, 'signup_trainee');
    await tester.enterText(find.byKey(const Key('iti')), 'Govt ITI');
    await tester.enterText(find.byKey(const Key('phone')), '12345');
    await tapKey(tester, 'createAccount');
    expect(find.text('Please enter a 10-digit mobile number'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('phone')), '9876500000');
    cloud.offline = true;
    await tapKey(tester, 'createAccount');
    expect(find.textContaining('Could not save'), findsOneWidget);
    expect(state.user, isNull);
    cloud.offline = false;
    await tapKey(tester, 'createAccount');
    expect(state.profile!.fullName, 'Rahul Suresh More');
  });

  testWidgets('details are asked once, then Google login only', (tester) async {
    final state = await startApp(tester);
    await signIn(tester);
    final p = state.profile!;
    expect(p.fullName, 'Sarvesh Pawar');
    expect(p.phone, '9876543210');
    expect(p.trades, ['fitter', 'plumber']);
    expect(p.code, hasLength(6));
    expect(find.text('My trades'), findsOneWidget);

    await state.signOut();
    await tester.pumpAndSettle();
    await tapKey(tester, 'google');
    // Straight in: no form, no trade picker.
    expect(find.byKey(const Key('first')), findsNothing);
    expect(find.text('Pick your trade'), findsOneWidget);
    expect(state.profile!.code, p.code);
  });

  testWidgets('details can be corrected in Profile', (tester) async {
    final state = await startApp(tester);
    await signIn(tester);
    final code = state.profile!.code;
    await tester.tap(find.byIcon(Icons.person_rounded));
    await tester.pumpAndSettle();
    await tapKey(tester, 'editProfile');
    await tester.enterText(find.byKey(const Key('last')), 'patil');
    await tapKey(tester, 'createAccount');
    expect(find.text('Sarvesh Patil'), findsOneWidget);
    expect(state.profile!.code, code);
    final online = await state.accounts.find(state.profile!.uid);
    expect(online!.fullName, 'Sarvesh Patil');
  });

  testWidgets('instructor: trades → Plumber → Jumbo → pay → library', (
    tester,
  ) async {
    final state = await startApp(tester);
    await signIn(tester);
    expect(find.text('Pick your trade'), findsOneWidget);
    expect(find.byKey(const Key('trade_fitter')), findsOneWidget);

    await tapKey(tester, 'trade_plumber');
    // One-year trade: Jumbo is ₹499, mock papers are not ready yet.
    expect(textOf(tester, 'jumboPrice'), '₹499');
    expect(find.textContaining('5 of 7 ready now'), findsOneWidget);

    await tapKey(tester, 'buyJumbo');
    expect(find.text('Checkout'), findsOneWidget);
    expect(textOf(tester, 'total'), '₹499');

    await tapKey(tester, 'pay');
    expect(find.byKey(const Key('success')), findsOneWidget);
    expect(
      state.entitlements.canOpen('plumber', ModuleKind.interactive, 1),
      isTrue,
    );

    await tapKey(tester, 'openLibrary');
    expect(find.text('My library'), findsOneWidget);
    expect(find.text('पाठ नियोजन 1–81'), findsOneWidget);
  });

  testWidgets('two-year trade: year switch changes the Jumbo price', (
    tester,
  ) async {
    await startApp(tester, signedIn);
    await tapKey(tester, 'trade_employability');
    expect(textOf(tester, 'jumboPrice'), '₹998');
    await tapKey(tester, 'scope_y1');
    expect(textOf(tester, 'jumboPrice'), '₹499');
  });

  testWidgets('single modules go to the cart and check out together', (
    tester,
  ) async {
    final state = await startApp(tester, signedIn);
    await tapKey(tester, 'trade_plumber');
    await tapKey(tester, 'module_lesson_plans');
    await tapKey(tester, 'module_split_up');
    expect(state.cart, hasLength(2));
    expect(state.cartTotal, 99 + 99);
    await tapKey(tester, 'cartBar');
    expect(textOf(tester, 'total'), '₹198');
    await tapKey(tester, 'pay');
    expect(state.entitlements.openCount('plumber', 1), 2);
  });

  testWidgets('a module with no content cannot be bought yet', (tester) async {
    await startApp(tester, signedIn);
    await tapKey(tester, 'trade_copa');
    final lab = find.byKey(const Key('module_digital_lab'));
    expect(
      find.descendant(of: lab, matching: find.text('Soon')),
      findsOneWidget,
    );
    final plans = find.byKey(const Key('module_lesson_plans'));
    expect(
      find.descendant(of: plans, matching: find.text('+ Add')),
      findsOneWidget,
    );
  });

  testWidgets('an owned module with no content says Soon', (tester) async {
    await startApp(tester, {
      ...signedIn,
      'preview_purchases': ['copa_jumbo_y1'],
    });
    await tapKey(tester, 'trade_copa');
    Finder inModule(String id, String text) => find.descendant(
      of: find.byKey(Key('module_$id')),
      matching: find.text(text),
    );
    expect(inModule('digital_lab', 'Soon'), findsOneWidget);
    expect(inModule('lesson_plans', 'Open'), findsOneWidget);
  });

  testWidgets('trainee sees the practice home', (tester) async {
    await startApp(tester);
    await signIn(tester, trainee: true);
    expect(find.byKey(const Key('tile-Tests')), findsOneWidget);
  });

  testWidgets('sign out goes back to welcome', (tester) async {
    await startApp(tester, signedIn);
    await tester.tap(find.byIcon(Icons.person_rounded));
    await tester.pumpAndSettle();
    await tapKey(tester, 'signOut');
    expect(find.byKey(const Key('google')), findsOneWidget);
  });

  testWidgets('purchases survive a restart', (tester) async {
    SharedPreferences.setMockInitialValues({
      ...signedIn,
      'preview_purchases': ['plumber_jumbo_y1'],
    });
    final state = AppState();
    await state.load();
    expect(state.user?.name, 'Sarvesh Pawar');
    expect(state.entitlements.openCount('plumber', 1), 7);
  });
}
