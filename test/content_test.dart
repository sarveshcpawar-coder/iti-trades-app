import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:iti_trades/widgets/online_page.dart' show pageName;
import 'package:iti_trades/models/catalog.dart';
import 'package:iti_trades/models/content.dart';

void main() {
  test('every lesson page and every PDF is online', () {
    final online = File('firebase/docs.txt').readAsLinesSync().toSet();
    for (final byModule in contentLibrary.values) {
      for (final items in byModule.values) {
        for (final c in items) {
          if (c.isPdf) {
            // Kept online; must be listed in the record of uploaded files.
            expect(online, contains(c.asset), reason: c.asset);
            continue;
          }
          final f = File('online/${pageName(c)}.html');
          expect(f.existsSync(), isTrue, reason: c.asset);
          expect(
            f.readAsStringSync().trimLeft().toLowerCase(),
            startsWith('<!doctype html'),
            reason: c.asset,
          );
        }
      }
    }
  });

  test('content only for trades that exist, in years they have', () {
    for (final e in contentLibrary.entries) {
      final trade = tradeById(e.key);
      for (final items in e.value.values) {
        for (final c in items) {
          expect(
            c.years.every((y) => y >= 1 && y <= trade.years),
            isTrue,
            reason: c.title,
          );
        }
      }
    }
  });

  test('every trade has moving lessons', () {
    for (final t in trades.where((t) => t.id != 'employability')) {
      expect(
        contentFor(t.id, ModuleKind.interactive, 1),
        isNotEmpty,
        reason: t.id,
      );
    }
    expect(contentFor('employability', ModuleKind.interactive, 2), isNotEmpty);
    expect(contentFor('plumber', ModuleKind.lessonPlans, 1), hasLength(1));
    expect(tradeHasContent('plumber', YearScope.year1), isTrue);
    expect(tradeHasContent('employability', YearScope.both), isTrue);
  });

  test('plans, split-up and diary for every trade, in every year', () {
    for (final t in trades.where((t) => t.group != TradeGroup.common)) {
      for (var y = 1; y <= t.years; y++) {
        for (final m in [
          ModuleKind.lessonPlans,
          ModuleKind.demoPlans,
          ModuleKind.splitUp,
        ]) {
          expect(contentFor(t.id, m, y), hasLength(1), reason: '${t.id} $m $y');
        }
      }
      final days = jsonDecode(
        File('assets/diary/${t.id}.json').readAsStringSync(),
      ) as List;
      expect(days, hasLength(240 * t.years), reason: t.id);
      expect((days.first as Map)['w'], 1);
      expect((days.last as Map)['w'], 48 * t.years);
      expect(
        days.every((d) => (d as Map)['p'] != '' && d['t'] != ''),
        isTrue,
        reason: t.id,
      );
    }
  });

  test('labs and Wireman notes', () {
    for (final t in ['fitter', 'electrician', 'wireman', 'welder', 'plumber']) {
      expect(contentFor(t, ModuleKind.digitalLab, 1), hasLength(1), reason: t);
    }
    expect(contentFor('wireman', ModuleKind.mockPapers, 2), hasLength(1));
  });

  test('the moving lessons have their drawings', () {
    String read(String f) => File('assets/content/$f').readAsStringSync();
    for (final (page, drawings) in [
      ('plumber.html', 'anim_valves.js'),
      ('employability.html', 'anim_life.js'),
      ('fitter.html', 'anim_lathe.js'),
      ('welder.html', 'anim_weld.js'),
      ('electrician.html', 'anim_electric.js'),
      ('wireman.html', 'anim_electric.js'),
      ('copa.html', 'anim_copa.js'),
    ]) {
      final html = read(page);
      // A page can use several drawing files.
      final js = RegExp(r'src="(anim_\w+\.js)"')
          .allMatches(html)
          .map((m) => read(m[1]!))
          .join();
      // The engine must come before the drawings.
      expect(
        html,
        matches(RegExp('src="anim.js"></script>\\s*<script src="$drawings"')),
      );
      // Lessons can be in the page or in its lessons_*.js files.
      final lessons = RegExp(r'src="(lessons_\w+\.js)"')
          .allMatches(html)
          .map((m) => read(m[1]!))
          .fold(html, (a, b) => a + b);
      final scenes = RegExp(r"(?:scene:|\bA\()'(\w+)'")
          .allMatches(lessons)
          .toList();
      expect(scenes, isNotEmpty);
      for (final m in scenes) {
        expect(js, contains('SC.${m[1]} = '), reason: m[1]);
      }
    }
  });
}
