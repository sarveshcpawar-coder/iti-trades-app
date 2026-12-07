/// The catalogue: which trades exist, how many years each has, which
/// modules are sold, and what each costs. Prices are in whole rupees and
/// include GST. Change prices here, in one place.
library;

enum ModuleKind { interactive, documents, mockPapers, digitalLab }

extension ModuleKindInfo on ModuleKind {
  String get id => switch (this) {
    ModuleKind.interactive => 'interactive',
    ModuleKind.documents => 'documents',
    ModuleKind.mockPapers => 'mock_papers',
    ModuleKind.digitalLab => 'digital_lab',
  };

  String get title => switch (this) {
    ModuleKind.interactive => 'Interactive module',
    ModuleKind.documents => 'Documents',
    ModuleKind.mockPapers => 'Mock papers',
    ModuleKind.digitalLab => 'Digital lab',
  };

  String get subtitle => switch (this) {
    ModuleKind.interactive =>
      'Teach on projector or tablet, chapter by chapter',
    ModuleKind.documents => 'Lesson plan, demo plan, syllabus split-up',
    ModuleKind.mockPapers =>
      'Chapter-wise papers with answer key, ready to print',
    ModuleKind.digitalLab => 'Virtual practicals, assignable to trainees',
  };
}

/// What a purchase covers in time: one year of the course, or both.
enum YearScope { year1, year2, both }

extension YearScopeInfo on YearScope {
  String get id => switch (this) {
    YearScope.year1 => 'y1',
    YearScope.year2 => 'y2',
    YearScope.both => 'both',
  };

  String get title => switch (this) {
    YearScope.year1 => '1st year',
    YearScope.year2 => '2nd year',
    YearScope.both => 'Both years',
  };

  /// The course years this scope opens.
  Set<int> get years => switch (this) {
    YearScope.year1 => {1},
    YearScope.year2 => {2},
    YearScope.both => {1, 2},
  };
}

/// Price of one product for one year and for both years.
class PricePair {
  const PricePair(this.oneYear, this.bothYears);
  final int oneYear;
  final int bothYears;

  int forScope(YearScope s) => s == YearScope.both ? bothYears : oneYear;
}

/// Default instructor prices from the plan (GST included).
class PriceList {
  const PriceList({
    this.jumbo = const PricePair(1499, 2499),
    this.modules = const {
      ModuleKind.interactive: PricePair(599, 999),
      ModuleKind.documents: PricePair(449, 699),
      ModuleKind.mockPapers: PricePair(299, 499),
      ModuleKind.digitalLab: PricePair(599, 999),
    },
  });

  final PricePair jumbo;
  final Map<ModuleKind, PricePair> modules;

  int priceOf(Product p) => p.isJumbo
      ? jumbo.forScope(p.scope)
      : modules[p.module]!.forScope(p.scope);
}

class Trade {
  const Trade({
    required this.id,
    required this.name,
    required this.nameMr,
    required this.years,
    required this.ready,
    required this.icon,
  });

  final String id;
  final String name;
  final String nameMr;

  /// Course length in years (1 or 2).
  final int years;

  /// Content is ready to sell. Other trades show "coming soon".
  final bool ready;

  /// Name of the Material icon used as the trade's picture.
  final String icon;

  /// The year choices a buyer sees for this trade.
  List<YearScope> get scopes =>
      years == 1 ? const [YearScope.year1] : YearScope.values;
}

/// Something a buyer can pay for: either the Jumbo (all four modules) or one
/// module, for a trade and a span of years.
class Product {
  const Product.jumbo(this.tradeId, this.scope) : module = null;
  const Product.module(this.tradeId, ModuleKind this.module, this.scope);

  final String tradeId;
  final ModuleKind? module;
  final YearScope scope;

  bool get isJumbo => module == null;

  /// The id this product will have in Google Play Console.
  /// Play allows lowercase letters, digits, underscores and dots.
  String get playId =>
      '${tradeId}_${isJumbo ? 'jumbo' : module!.id}_${scope.id}';

  static Product? fromPlayId(String id) {
    final parts = id.split('_');
    if (parts.length < 3) return null;
    final scope = YearScope.values.where((s) => s.id == parts.last).firstOrNull;
    if (scope == null) return null;
    final trade = parts.first;
    final middle = parts.sublist(1, parts.length - 1).join('_');
    if (middle == 'jumbo') return Product.jumbo(trade, scope);
    final kind = ModuleKind.values.where((k) => k.id == middle).firstOrNull;
    return kind == null ? null : Product.module(trade, kind, scope);
  }

  @override
  bool operator ==(Object other) => other is Product && other.playId == playId;
  @override
  int get hashCode => playId.hashCode;
  @override
  String toString() => playId;
}

const trades = <Trade>[
  Trade(
    id: 'plumber',
    name: 'Plumber',
    nameMr: 'प्लंबर',
    years: 1,
    ready: true,
    icon: 'plumbing',
  ),
  Trade(
    id: 'employability',
    name: 'Employability Skills',
    nameMr: 'रोजगारक्षमता कौशल्ये',
    years: 2,
    ready: true,
    icon: 'work',
  ),
  Trade(
    id: 'fitter',
    name: 'Fitter',
    nameMr: 'फिटर',
    years: 2,
    ready: false,
    icon: 'build',
  ),
  Trade(
    id: 'electrician',
    name: 'Electrician',
    nameMr: 'इलेक्ट्रिशियन',
    years: 2,
    ready: false,
    icon: 'electrical_services',
  ),
  Trade(
    id: 'copa',
    name: 'COPA',
    nameMr: 'कोपा',
    years: 1,
    ready: false,
    icon: 'computer',
  ),
  Trade(
    id: 'welder',
    name: 'Welder',
    nameMr: 'वेल्डर',
    years: 1,
    ready: false,
    icon: 'local_fire_department',
  ),
];

Trade tradeById(String id) => trades.firstWhere((t) => t.id == id);
