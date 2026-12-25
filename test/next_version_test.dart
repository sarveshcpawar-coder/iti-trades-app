import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iti_trades/main.dart';
import 'package:iti_trades/models/catalog.dart';
import 'package:iti_trades/models/entitlements.dart';
import 'package:iti_trades/models/mock_test.dart';
import 'package:iti_trades/models/videos.dart';
import 'package:iti_trades/screens/mock_test/tests_screen.dart';
import 'package:iti_trades/screens/video_screen.dart';
import 'package:iti_trades/state/app_state.dart';
import 'package:iti_trades/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const y1 = YearScope.year1, y2 = YearScope.year2, both = YearScope.both;
const videos = ModuleKind.videos;

Future<AppState> start(
  WidgetTester tester, {
  String role = 'instructor',
  Size size = const Size(392, 850),
  Map<String, Object> prefs = const {},
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({
    'user_name': 'Ravi Patil',
    'user_phone': '9876543210',
    'user_role': role,
    ...prefs,
  });
  final state = AppState();
  await state.load();
  await tester.pumpWidget(KaushalyaApp(state: state));
  await tester.pumpAndSettle();
  return state;
}

void main() {
  group('cart', () {
    AppState shop([List<Product> owned = const []]) =>
        AppState()..entitlements = Entitlements(owned);

    test('two single years become one both-years item', () {
      final s = shop()
        ..addToCart(const Product.jumbo('fitter', y1))
        ..addToCart(const Product.jumbo('fitter', y2));
      expect(s.cart, const [Product.jumbo('fitter', both)]);
      expect(s.cartTotal, 998);
    });

    test('a year already in the cart is not charged twice', () {
      final s = shop()
        ..addToCart(const Product.module('fitter', videos, y1))
        ..addToCart(const Product.module('fitter', videos, both));
      expect(s.cartTotal, 198);
    });

    test('an owned year is not charged again', () {
      final s = shop(const [Product.jumbo('fitter', y1)]);
      expect(s.priceFor(const Product.jumbo('fitter', both)), 499);
      s.addToCart(const Product.jumbo('fitter', both));
      expect(s.cart, const [Product.jumbo('fitter', y2)]);
      expect(s.cartTotal, 499);
      expect(s.inCart(const Product.jumbo('fitter', both)), isTrue);
    });

    test('a jumbo replaces only the single modules of its own year', () {
      final s = shop()
        ..addToCart(const Product.module('fitter', videos, both))
        ..addToCart(const Product.jumbo('fitter', y1));
      expect(s.cart.toSet(), {
        const Product.module('fitter', videos, y2),
        const Product.jumbo('fitter', y1),
      });
      expect(s.cartTotal, 99 + 499);
    });

    test('other trades stay, and one year can be taken out', () {
      final s = shop()
        ..addToCart(const Product.jumbo('plumber', y1))
        ..addToCart(const Product.jumbo('fitter', both))
        ..removeFromCart(const Product.jumbo('fitter', y1));
      expect(s.cart.toSet(), {
        const Product.jumbo('plumber', y1),
        const Product.jumbo('fitter', y2),
      });
      s.removeFromCart(const Product.jumbo('fitter', both));
      expect(s.cart, const [Product.jumbo('plumber', y1)]);
    });
  });

  group('back button', () {
    testWidgets('goes to the home tab first, then asks', (tester) async {
      final calls = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (c) async {
          calls.add(c.method);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      final state = await start(tester);
      state.showTab(2);
      await tester.pumpAndSettle();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(state.homeTab, 0);
      expect(find.text('Exit the app?'), findsNothing);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Exit the app?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('stayInApp')));
      await tester.pumpAndSettle();
      expect(calls, isNot(contains('SystemNavigator.pop')));

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('exitApp')));
      await tester.pumpAndSettle();
      expect(calls, contains('SystemNavigator.pop'));
    });

    testWidgets('inside a page it only closes the page', (tester) async {
      await start(tester);
      await tester.tap(find.byKey(const Key('trade_fitter')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('buyJumbo')), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('buyJumbo')), findsNothing);
      expect(find.text('Exit the app?'), findsNothing);
    });
  });

  group('video', () {
    setUp(() => VideoScreen.usePlayer = false);
    tearDown(() => VideoScreen.usePlayer = true);

    testWidgets('10-second buttons, and the phone is upright again after '
        'full screen', (tester) async {
      final turned = <List<Object?>>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (c) async {
          if (c.method == 'SystemChrome.setPreferredOrientations') {
            turned.add(c.arguments as List<Object?>);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      // A tablet first, so that the phone size below is a change.
      final state = await start(tester, size: const Size(1280, 800));
      tester.view.physicalSize = const Size(392, 850);
      await tester.pumpAndSettle();
      expect(turned.last, ['DeviceOrientation.portraitUp']);

      await state.savePosition('abc', 60);
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .push(
            MaterialPageRoute<void>(
              builder: (_) => const VideoScreen(
                video: VideoLink(title: 'Demo', youtubeId: 'abc'),
              ),
            ),
          );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('forward10')));
      expect(state.positionOf('abc'), 70);
      await tester.tap(find.byKey(const Key('back10')));
      await tester.tap(find.byKey(const Key('back10')));
      expect(state.positionOf('abc'), 50);

      // They fade away, and a touch on the video brings them back.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('forward10')), warnIfMissed: false);
      expect(state.positionOf('abc'), 50);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('forward10')));
      expect(state.positionOf('abc'), 60);

      await tester.tap(find.byKey(const Key('fullscreen')));
      await tester.pumpAndSettle();
      expect(turned.last, contains('DeviceOrientation.landscapeLeft'));
      expect(find.byKey(const Key('forward10')), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(turned.last, ['DeviceOrientation.portraitUp']);
      await tester.pump(const Duration(seconds: 5));
    });
  });

  group('tests open in the chosen year', () {
    QuestionBank bank() => QuestionBank(
      tradeId: 'fitter',
      questions: [
        for (final y in const [1, 2])
          Question(
            id: 'q$y',
            chapter: 'Safety',
            year: y,
            q: 'Question of year $y?',
            options: const ['a', 'b', 'c', 'd'],
            answer: 0,
          ),
      ],
    );

    bool on(WidgetTester t, int y) =>
        t.widget<InkChip>(find.byKey(Key('year-$y'))).on;

    Future<void> open(WidgetTester tester, {int? year}) async {
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .push(
            MaterialPageRoute<void>(
              builder: (_) =>
                  TestsScreen(tradeIds: const ['fitter'], year: year),
            ),
          );
      await tester.pumpAndSettle();
    }

    setUp(() => questionBanks['fitter'] = bank());
    tearDown(questionBanks.clear);

    testWidgets('trainee in 2nd year', (tester) async {
      final s = await start(tester, role: 'trainee', prefs: {'course_year': 2});
      await open(tester);
      expect(on(tester, 2), isTrue);
      await tester.tap(find.byKey(const Key('year-1')));
      await tester.pumpAndSettle();
      expect(s.courseYear, 1);
    });

    testWidgets('instructor sees only the years they bought', (tester) async {
      await start(
        tester,
        prefs: {
          'preview_purchases': ['fitter_jumbo_y2'],
        },
      );
      await open(tester);
      expect(find.byKey(const Key('year-1')), findsNothing);
    });

    testWidgets('instructor with both years opens the one tapped', (
      tester,
    ) async {
      await start(
        tester,
        prefs: {
          'preview_purchases': ['fitter_jumbo_both'],
        },
      );
      await open(tester, year: 2);
      expect(on(tester, 2), isTrue);
    });
  });

  testWidgets('help and policies open from the profile on a small phone', (
    tester,
  ) async {
    final s = await start(tester, size: const Size(320, 640));
    s.showProfile();
    await tester.pumpAndSettle();
    Future<void> open(String key) async {
      await tester.scrollUntilVisible(
        find.byKey(Key(key)),
        200,
        scrollable: find.byType(Scrollable).hitTestable().first,
      );
      await tester.tap(find.byKey(Key(key)));
      await tester.pumpAndSettle();
    }

    await open('help');
    expect(find.byKey(const Key('reportProblem')), findsOneWidget);
    await tester.ensureVisible(find.text('I cannot print a test'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('I cannot print a test'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Finish the test first'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await open('policies');
    expect(find.byKey(const Key('privacyPolicy')), findsOneWidget);
    expect(find.textContaining('within 15 days'), findsOneWidget);
  });

  testWidgets('tests page fits a small phone with larger text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final id in ['plumber', 'electrician']) {
      applyQuestionFile(File('assets/tests/$id.json').readAsStringSync());
    }
    addTearDown(questionBanks.clear);
    await start(tester, role: 'trainee', size: const Size(320, 640));
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .push(
          MaterialPageRoute<void>(
            builder: (_) =>
                const TestsScreen(tradeIds: ['plumber', 'electrician']),
          ),
        );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('trade-electrician')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('subject-WCS')), findsNothing);
    await tester.scrollUntilVisible(
      find.byKey(const Key('subject-ES')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.byKey(const Key('subject-ES')), findsOneWidget);
  });
}
