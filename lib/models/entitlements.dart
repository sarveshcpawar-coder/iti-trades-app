import 'catalog.dart';

/// Decides what a user may open, from the products they own.
/// Kept free of Flutter so it is easy to test.
class Entitlements {
  Entitlements(Iterable<Product> owned) : owned = Set.unmodifiable(owned);

  final Set<Product> owned;

  /// True if the user may open [module] of [tradeId] for course [year].
  bool canOpen(String tradeId, ModuleKind module, int year) => owned.any(
    (p) =>
        p.tradeId == tradeId &&
        (p.isJumbo || p.module == module) &&
        p.scope.years.contains(year),
  );

  /// True if everything [p] would give is already owned, so buying it
  /// again would be a waste.
  bool covers(Product p) {
    final modules = p.isJumbo ? ModuleKind.values : [p.module!];
    return p.scope.years.every(
      (y) => modules.every((m) => canOpen(p.tradeId, m, y)),
    );
  }

  /// [items] as they should be paid for: nothing already owned, nothing twice,
  /// no single module that a Jumbo in the list already gives, and the two
  /// years of the same thing as one "both years" item.
  List<Product> toPay(Iterable<Product> items) {
    final perYear = <Product>{
      for (final p in items)
        for (final y in p.scope.years) p.forScope(_oneYear(y)),
    }..removeWhere(covers);
    perYear.removeWhere(
      (p) => !p.isJumbo && perYear.contains(Product.jumbo(p.tradeId, p.scope)),
    );
    final out = <Product>[];
    for (final p in perYear) {
      final both = p.forScope(YearScope.both);
      if (out.contains(both)) continue;
      final two = both.scope.years.every(
        (y) => perYear.contains(p.forScope(_oneYear(y))),
      );
      out.add(two ? both : p);
    }
    return out;
  }

  static YearScope _oneYear(int y) =>
      y == 1 ? YearScope.year1 : YearScope.year2;

  /// Number of modules of a trade the user can open in [year], out of 4.
  int openCount(String tradeId, int year) =>
      ModuleKind.values.where((m) => canOpen(tradeId, m, year)).length;
}
