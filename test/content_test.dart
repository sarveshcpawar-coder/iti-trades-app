import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:iti_trades/models/catalog.dart';
import 'package:iti_trades/models/content.dart';

void main() {
  test('every content file exists and is a real HTML page or PDF', () {
    for (final byModule in contentLibrary.values) {
      for (final items in byModule.values) {
        for (final c in items) {
          final f = File(c.asset);
          expect(f.existsSync(), isTrue, reason: c.asset);
          if (c.isPdf) {
            expect(
              String.fromCharCodes(f.readAsBytesSync().take(5)),
              '%PDF-',
              reason: c.asset,
            );
          } else {
            expect(
              f.readAsStringSync().trimLeft().toLowerCase(),
              startsWith('<!doctype html'),
              reason: c.asset,
            );
          }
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

  test('Plumber and Employability have content', () {
    expect(contentFor('plumber', ModuleKind.interactive, 1), isNotEmpty);
    expect(contentFor('employability', ModuleKind.interactive, 2), isNotEmpty);
    expect(contentFor('fitter', ModuleKind.interactive, 1), isEmpty);
    expect(contentFor('plumber', ModuleKind.lessonPlans, 1), hasLength(1));
    expect(tradeHasContent('plumber', YearScope.year1), isTrue);
    expect(tradeHasContent('fitter', YearScope.both), isFalse);
  });
}
