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

  /// Number of modules of a trade the user can open in [year], out of 4.
  int openCount(String tradeId, int year) =>
      ModuleKind.values.where((m) => canOpen(tradeId, m, year)).length;
}
