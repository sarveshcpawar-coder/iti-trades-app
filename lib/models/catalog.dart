/// The catalogue: which trades exist, how many years each has, which
/// modules are sold, and what each costs. Prices are in whole rupees and
/// include GST. Change prices here, in one place.
library;

enum ModuleKind {
  interactive,
  lessonPlans,
  demoPlans,
  splitUp,
  mockPapers,
  digitalLab,
  videos,
}

extension ModuleKindInfo on ModuleKind {
  String get id => switch (this) {
    ModuleKind.interactive => 'interactive',
    ModuleKind.lessonPlans => 'lesson_plans',
    ModuleKind.demoPlans => 'demo_plans',
    ModuleKind.splitUp => 'split_up',
    ModuleKind.mockPapers => 'mock_papers',
    ModuleKind.digitalLab => 'digital_lab',
    ModuleKind.videos => 'videos',
  };

  String get title => switch (this) {
    ModuleKind.interactive => 'Interactive lessons',
    ModuleKind.lessonPlans => 'Lesson plans',
    ModuleKind.demoPlans => 'Demo plans',
    ModuleKind.splitUp => 'Day-wise split-up',
    ModuleKind.mockPapers => 'Mock papers',
    ModuleKind.digitalLab => 'Digital lab',
    ModuleKind.videos => 'Videos',
  };

  String get subtitle => switch (this) {
    ModuleKind.interactive => 'Teach on projector · chapter-wise',
    ModuleKind.lessonPlans => 'Theory · print-ready',
    ModuleKind.demoPlans => 'Practical · step-wise',
    ModuleKind.splitUp => 'Full year · week by week',
    ModuleKind.mockPapers => 'Chapter-wise · with key',
    ModuleKind.digitalLab => 'Interactive practicals',
    ModuleKind.videos => 'Resumes where you left · timestamps',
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

  String get short => switch (this) {
    YearScope.year1 => '1st yr',
    YearScope.year2 => '2nd yr',
    YearScope.both => 'Both',
  };

  /// The course years this scope opens.
  Set<int> get years => switch (this) {
    YearScope.year1 => {1},
    YearScope.year2 => {2},
    YearScope.both => {1, 2},
  };
}

/// Default prices (GST included). Single modules are priced per year; both
/// years cost twice the yearly price. The Jumbo opens every module.
class PriceList {
  const PriceList({
    this.jumboOneYear = 499,
    this.jumboBothYears = 998,
    this.traineeModule = 49,
    this.modulePerYear = const {
      ModuleKind.interactive: 99,
      ModuleKind.lessonPlans: 99,
      ModuleKind.demoPlans: 99,
      ModuleKind.splitUp: 99,
      ModuleKind.mockPapers: 99,
      ModuleKind.digitalLab: 99,
      ModuleKind.videos: 99,
    },
  });

  final int jumboOneYear;
  final int jumboBothYears;

  /// Every trainee module (videos, lab, question bank, mock tests) costs the
  /// same.
  final int traineeModule;
  final Map<ModuleKind, int> modulePerYear;

  int priceOf(Product p) {
    if (p.isJumbo) {
      return p.scope == YearScope.both ? jumboBothYears : jumboOneYear;
    }
    return modulePerYear[p.module]! * p.scope.years.length;
  }

  /// What buying every module singly would cost for [scope].
  int singlesTotal(YearScope scope) =>
      modulePerYear.values.reduce((a, b) => a + b) * scope.years.length;

  int get cheapestModule =>
      modulePerYear.values.reduce((a, b) => a < b ? a : b);
}

enum TradeGroup { engineering, nonEngineering, common }

class Trade {
  const Trade({
    required this.id,
    required this.name,
    required this.nameMr,
    required this.years,
    required this.nsqf,
    required this.group,
    required this.art,
    required this.tint,
  });

  final String id;
  final String name;
  final String nameMr;

  /// Course length in years (1 or 2).
  final int years;
  final String nsqf;
  final TradeGroup group;

  /// Illustration file under assets/art/, without .png.
  final String art;

  /// Background colour of the illustration, as 0xAARRGGBB.
  final int tint;

  /// The year choices a buyer sees for this trade.
  List<YearScope> get scopes =>
      years == 1 ? const [YearScope.year1] : YearScope.values;

  String get yearsLabel => years == 1 ? '1 yr' : '$years yrs';
}

/// Something a buyer can pay for: either the Jumbo (all modules) or one
/// module, for a trade and a span of years.
class Product {
  const Product.jumbo(this.tradeId, this.scope) : module = null;
  const Product.module(this.tradeId, ModuleKind this.module, this.scope);

  final String tradeId;
  final ModuleKind? module;
  final YearScope scope;

  bool get isJumbo => module == null;

  /// The same thing for another year.
  Product forScope(YearScope s) =>
      isJumbo ? Product.jumbo(tradeId, s) : Product.module(tradeId, module!, s);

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
    if (!trades.any((t) => t.id == trade)) return null;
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

/// Fitter and Electrician lead, as the biggest trades. Every trade is shown
/// and priced the same way.
const trades = <Trade>[
  Trade(
    id: 'fitter',
    name: 'Fitter',
    nameMr: 'फिटर',
    years: 2,
    nsqf: 'NSQF 4',
    group: TradeGroup.engineering,
    art: 'vice',
    tint: 0xFFFFF3C4,
  ),
  Trade(
    id: 'electrician',
    name: 'Electrician',
    nameMr: 'इलेक्ट्रिशियन',
    years: 2,
    nsqf: 'NSQF 4',
    group: TradeGroup.engineering,
    art: 'elec',
    tint: 0xFFE3F4FF,
  ),
  Trade(
    id: 'wireman',
    name: 'Wireman',
    nameMr: 'वायरमन',
    years: 2,
    nsqf: 'NSQF 3',
    group: TradeGroup.engineering,
    art: 'elec',
    tint: 0xFFFFF4D6,
  ),
  Trade(
    id: 'plumber',
    name: 'Plumber',
    nameMr: 'प्लंबर',
    years: 1,
    nsqf: 'NSQF 2.5',
    group: TradeGroup.engineering,
    art: 'pipe',
    tint: 0xFFE2F7EE,
  ),
  Trade(
    id: 'welder',
    name: 'Welder',
    nameMr: 'वेल्डर',
    years: 1,
    nsqf: 'NSQF 2.5',
    group: TradeGroup.engineering,
    art: 'weld',
    tint: 0xFFFFE6F0,
  ),
  Trade(
    id: 'copa',
    name: 'COPA',
    nameMr: 'कोपा',
    years: 1,
    nsqf: 'NSQF 3.5',
    group: TradeGroup.nonEngineering,
    art: 'copa',
    tint: 0xFFEEE8FF,
  ),
  Trade(
    id: 'employability',
    name: 'Employability',
    nameMr: 'रोजगारक्षमता',
    years: 2,
    nsqf: 'All trades',
    group: TradeGroup.common,
    art: 'emp',
    tint: 0xFFF3FAD9,
  ),
];

Trade tradeById(String id) => trades.firstWhere((t) => t.id == id);
