import 'catalog.dart';

/// One piece of teaching content: an interactive HTML page bundled with the
/// app (later: downloaded from the server and stored encrypted).
class ContentItem {
  const ContentItem({
    required this.title,
    required this.asset,
    required this.years,
  });

  final String title;

  /// Path of the HTML file inside the app, under assets/content/.
  final String asset;

  /// Course years this item belongs to.
  final Set<int> years;
}

/// What content exists for each trade and module. A module with no entry
/// shows "coming in the next update".
const contentLibrary = <String, Map<ModuleKind, List<ContentItem>>>{
  'plumber': {
    ModuleKind.interactive: [
      ContentItem(
        title: 'प्लंबर अभ्यास वर्ग (Plumber class)',
        asset: 'assets/content/plumber.html',
        years: {1},
      ),
    ],
    ModuleKind.digitalLab: [
      ContentItem(
        title: 'Pipe Fitting Lab',
        asset: 'assets/content/plumber_lab.html',
        years: {1},
      ),
    ],
  },
  'employability': {
    ModuleKind.interactive: [
      ContentItem(
        title: 'रोजगारक्षमता कौशल्ये वर्ग (Employability class)',
        asset: 'assets/content/employability.html',
        years: {1, 2},
      ),
    ],
  },
};

List<ContentItem> contentFor(String tradeId, ModuleKind module, int year) =>
    (contentLibrary[tradeId]?[module] ?? const [])
        .where((c) => c.years.contains(year))
        .toList();
