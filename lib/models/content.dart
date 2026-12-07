import 'catalog.dart';

/// One piece of teaching content bundled with the app: an interactive HTML
/// page or a printable PDF (later: downloaded from the server, encrypted).
class ContentItem {
  const ContentItem({
    required this.title,
    required this.asset,
    required this.years,
    this.subtitle = '',
  });

  final String title;
  final String subtitle;

  bool get isPdf => asset.endsWith('.pdf');

  /// Path of the HTML file inside the app, under assets/content/.
  final String asset;

  /// Course years this item belongs to.
  final Set<int> years;
}

/// What content exists for each trade and module. A module with no entry
/// shows "coming in the next update".
const contentLibrary = <String, Map<ModuleKind, List<ContentItem>>>{
  'plumber': {
    ModuleKind.documents: [
      ContentItem(
        title: 'पाठ नियोजन (Lesson Plans) 1–81',
        subtitle: '86 plans, LO-wise · 178 pages',
        asset: 'assets/docs/Plumber_Lesson_Plans.pdf',
        years: {1},
      ),
      ContentItem(
        title: 'प्रात्यक्षिक नियोजन (Demo Plans) 1–60',
        subtitle: '60 plans, LO-wise · 125 pages',
        asset: 'assets/docs/Plumber_Demo_Plans.pdf',
        years: {1},
      ),
      ContentItem(
        title: 'Split-up (48 weeks, day-wise)',
        subtitle: 'Day-wise practical and theory · 19 pages',
        asset: 'assets/docs/Plumber_Split_Up.pdf',
        years: {1},
      ),
    ],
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
