import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:iti_trades/main.dart';
import 'package:iti_trades/models/catalog.dart';
import 'package:iti_trades/models/entitlements.dart';
import 'package:iti_trades/models/mock_test.dart';
import 'package:iti_trades/models/register.dart';
import 'package:iti_trades/screens/checkout_screen.dart';
import 'package:iti_trades/screens/help_screens.dart';
import 'package:iti_trades/screens/mock_test/result_screen.dart';
import 'package:iti_trades/screens/mock_test/test_screen.dart';
import 'package:iti_trades/screens/mock_test/tests_screen.dart';
import 'package:iti_trades/screens/register/attendance_screen.dart';
import 'package:iti_trades/screens/register/diary_screen.dart';
import 'package:iti_trades/screens/register/summary_screen.dart';
import 'package:iti_trades/screens/trade_screen.dart';
import 'package:iti_trades/state/app_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Opens the pages with the phone's letters set larger: nothing may be cut
/// off or run over its box.
void main() {
  for (final (language, scale) in [('en', 1.3), ('en', 2.0), ('mr', 1.3)]) {
    for (final role in ['trainee', 'instructor']) {
      testWidgets('$role pages fit in $language with letters at $scale', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(360, 760);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        applyQuestionFile(File('assets/tests/plumber.json').readAsStringSync());
        addTearDown(questionBanks.clear);
        SharedPreferences.setMockInitialValues({
          'user_name': 'Rahul Suresh More',
          'user_phone': '9876543210',
          'user_role': role,
          'menu_language': language,
        });

        final cut = <String>[];
        final old = FlutterError.onError;
        var page = 'start';
        FlutterError.onError = (d) => cut.add(
          '$page: ${d.exceptionAsString().split('\n').first} '
          '${RegExp(r'\S+\.dart:\d+').firstMatch(d.toString())?.group(0)}',
        );
        try {
          final s = AppState();
          await s.load();
          s.entitlements = Entitlements(const [
            Product.jumbo('plumber', YearScope.year1),
          ]);
          final b = Batch(
            id: 'b1',
            name: 'Plumber 2026-27 morning shift',
            tradeId: 'plumber',
            start: DateTime(2026, 8, 3),
            trainees: [
              const Trainee(id: 't1', name: 'RAHUL SURESH MORE'),
              const Trainee(id: 't2', name: 'CHANDRASHEKHAR VENKATESH PATIL'),
            ],
          );
          s.batches.add(b);
          await tester.pumpWidget(KaushalyaApp(state: s));
          await tester.pumpAndSettle();
          Future<void> look(String name) async {
            page = name;
            // Not pumpAndSettle: some pages keep a spinner in tests.
            for (var i = 0; i < 6; i++) {
              await tester.pump(const Duration(milliseconds: 200));
            }
            for (final e in find.byType(Scrollable).evaluate().toList()) {
              if (!e.mounted) continue;
              final p =
                  ((e as StatefulElement).state as ScrollableState).position;
              if (!p.hasContentDimensions) continue;
              for (var y = 0.0; y < p.maxScrollExtent; y += 500) {
                p.jumpTo(y);
                await tester.pump();
              }
            }
          }

          for (var i = 0; i < (role == 'trainee' ? 5 : 4); i++) {
            s.showTab(i);
            await look('tab $i');
          }
          final nav = tester.state<NavigatorState>(
            find.byType(Navigator).first,
          );
          final t = questionBanks['plumber']!.fullTests(1).first;
          final a = Attempt(t, paperFor(t))..chosen[0] = 1;
          final day = DateTime(2026, 8, 5);
          for (final (name, w) in <(String, Widget)>[
            ('tests', const TestsScreen(tradeIds: ['plumber'])),
            ('start test', StartTestScreen(test: t)),
            ('test', TestScreen(test: t, questions: paperFor(t))),
            ('result', ResultScreen(result: a.finish())),
            ('answers', AnswersScreen(a.finish())),
            ('help', const HelpScreen()),
            ('policies', const PoliciesScreen()),
            if (role == 'instructor') ...[
              ('trade', TradeScreen(trade: tradeById('fitter'))),
              ('checkout', const CheckoutScreen()),
              ('attendance', AttendanceScreen(batch: b, date: day)),
              ('diary', DiaryScreen(batch: b)),
              ('summary', SummaryScreen(batch: b)),
            ],
          ]) {
            if (name == 'checkout') {
              s.addToCart(const Product.jumbo('fitter', YearScope.both));
            }
            page = name;
            nav.push(MaterialPageRoute<void>(builder: (_) => w));
            await tester.pump();
            await tester.pump(const Duration(seconds: 1));
            await look(name);
            nav.pop();
            await tester.pump();
            await tester.pump(const Duration(seconds: 1));
          }
        } finally {
          FlutterError.onError = old;
        }
        expect(cut.toSet(), isEmpty);
      });
    }
  }
}
