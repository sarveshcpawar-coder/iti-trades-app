import 'package:flutter_test/flutter_test.dart';
import 'package:iti_trades/models/catalog.dart';
import 'package:iti_trades/models/entitlements.dart';
import 'package:iti_trades/state/app_state.dart';

void main() {
  group('Entitlements', () {
    test('nothing owned opens nothing', () {
      final e = Entitlements(const []);
      expect(e.canOpen('plumber', ModuleKind.interactive, 1), isFalse);
    });

    test('Jumbo for both years opens every module in both years', () {
      final e = Entitlements(const [
        Product.jumbo('employability', YearScope.both),
      ]);
      for (final m in ModuleKind.values) {
        expect(e.canOpen('employability', m, 1), isTrue);
        expect(e.canOpen('employability', m, 2), isTrue);
      }
    });

    test('Jumbo for 1st year does not open 2nd year', () {
      final e = Entitlements(const [
        Product.jumbo('employability', YearScope.year1),
      ]);
      expect(e.canOpen('employability', ModuleKind.lessonPlans, 1), isTrue);
      expect(e.canOpen('employability', ModuleKind.lessonPlans, 2), isFalse);
    });

    test('a single module opens only that module', () {
      final e = Entitlements(const [
        Product.module('plumber', ModuleKind.mockPapers, YearScope.year1),
      ]);
      expect(e.canOpen('plumber', ModuleKind.mockPapers, 1), isTrue);
      expect(e.canOpen('plumber', ModuleKind.digitalLab, 1), isFalse);
      expect(e.openCount('plumber', 1), 1);
    });

    test('one trade does not open another trade', () {
      final e = Entitlements(const [Product.jumbo('plumber', YearScope.year1)]);
      expect(e.canOpen('employability', ModuleKind.interactive, 1), isFalse);
    });

    test('covers: Jumbo covers its singles; two halves cover both years', () {
      final e = Entitlements(const [
        Product.jumbo('employability', YearScope.year1),
        Product.module(
          'employability',
          ModuleKind.lessonPlans,
          YearScope.year2,
        ),
      ]);
      expect(
        e.covers(
          const Product.module(
            'employability',
            ModuleKind.interactive,
            YearScope.year1,
          ),
        ),
        isTrue,
      );
      expect(
        e.covers(
          const Product.module(
            'employability',
            ModuleKind.lessonPlans,
            YearScope.both,
          ),
        ),
        isTrue,
      );
      expect(
        e.covers(const Product.jumbo('employability', YearScope.both)),
        isFalse,
      );
    });
  });

  group('Product ids for Google Play', () {
    test('round-trip every product', () {
      for (final t in trades) {
        for (final s in YearScope.values) {
          final all = [
            Product.jumbo(t.id, s),
            for (final m in ModuleKind.values) Product.module(t.id, m, s),
          ];
          for (final p in all) {
            expect(
              RegExp(r'^[a-z0-9_.]+$').hasMatch(p.playId),
              isTrue,
              reason: p.playId,
            );
            expect(Product.fromPlayId(p.playId), p);
          }
        }
      }
    });

    test('rejects junk ids', () {
      expect(Product.fromPlayId('nonsense'), isNull);
      expect(Product.fromPlayId('plumber_gold_y1'), isNull);
      expect(Product.fromPlayId('plumber_jumbo_y9'), isNull);
    });
  });

  group('Prices', () {
    const prices = PriceList();

    test('plan defaults', () {
      expect(prices.priceOf(const Product.jumbo('x', YearScope.both)), 2499);
      expect(prices.priceOf(const Product.jumbo('x', YearScope.year1)), 1499);
    });

    test('Jumbo is cheaper than buying every module singly', () {
      for (final s in YearScope.values) {
        final singles = ModuleKind.values
            .map((m) => prices.priceOf(Product.module('x', m, s)))
            .reduce((a, b) => a + b);
        expect(prices.priceOf(Product.jumbo('x', s)), lessThan(singles));
      }
    });

    test('rupees uses Indian grouping', () {
      expect(rupees(99), '₹99');
      expect(rupees(2499), '₹2,499');
      expect(rupees(15000), '₹15,000');
      expect(rupees(124999), '₹1,24,999');
    });
  });

  test('Fitter and Electrician lead the catalogue', () {
    expect(trades.take(2).map((t) => t.id), ['fitter', 'electrician']);
  });

  test('every ready trade has 1 or 2 years', () {
    for (final t in trades) {
      expect(t.years, inInclusiveRange(1, 2));
      expect(t.scopes, isNotEmpty);
    }
  });
}
