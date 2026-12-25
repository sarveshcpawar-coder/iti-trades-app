import 'package:material_ui/material_ui.dart' hide Text;

import '../l10n/tr.dart';
import '../models/catalog.dart';
import '../models/content.dart';
import '../models/videos.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/online_page.dart';
import '../widgets/pdf_view.dart';
import 'mock_test/tests_screen.dart';
import 'video_screen.dart';

/// Opens one lesson, plan or lab: PDFs page by page with Print, HTML pages
/// inside the app.
class ContentScreen extends StatelessWidget {
  const ContentScreen({super.key, required this.item, this.year});
  final ContentItem item;

  /// The course year it was opened for, when that is one year.
  final int? year;

  @override
  Widget build(BuildContext context) => item.isTests
      ? TestsScreen(tradeIds: [item.testsTrade], year: year)
      : item.isVideo || item.isBunny
      ? VideoScreen(
          video: VideoLink(
            title: item.title,
            youtubeId: item.isBunny ? item.bunnyId : item.youtubeId,
            chapters: item.chapters,
            bunny: item.isBunny,
          ),
        )
      : Scaffold(
          backgroundColor: K.cream,
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                  child: Row(
                    children: [
                      SquareButton(
                        icon: Icons.arrow_back,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: K.serifStyle(20),
                            ),
                            if (item.subtitle.isNotEmpty)
                              Text(
                                item.subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: K.muted,
                                  fontSize: 13,
                                ),
                              ),
                          ],
                        ),
                      ),
                      const FullscreenButton(),
                    ],
                  ),
                ),
                Container(height: 2, color: K.ink),
                Expanded(
                  child: item.isPdf
                      ? PdfView(path: item.asset, title: item.title)
                      : OnlinePage(name: pageName(item)),
                ),
              ],
            ),
          ),
        );
}

/// Opens what [module] of [tradeId] holds for the years in [scope]. With more
/// than one item, lets the user pick.
void openModule(
  BuildContext context,
  String tradeId,
  ModuleKind module,
  Iterable<int> years,
) {
  final items = <ContentItem>{
    for (final y in years) ...contentFor(tradeId, module, y),
  }.toList();
  if (items.isEmpty) return;
  final year = years.length == 1 ? years.first : null;
  void open(ContentItem c) => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => ContentScreen(item: c, year: year),
    ),
  );
  if (items.any((c) => c.folder.isNotEmpty)) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            FolderScreen(title: module.title, module: module, items: items),
      ),
    );
    return;
  }
  if (items.length == 1) return open(items.first);
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: K.cream,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(module.title, style: K.serifStyle(22)),
            const SizedBox(height: 12),
            for (final c in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InkBox(
                  padding: const EdgeInsets.all(14),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    open(c);
                  },
                  child: Row(
                    children: [
                      ModuleIcon(
                        moduleIcon(module),
                        color: moduleColor(module),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          c.title,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// Content grouped into syllabus-module folders. Each folder holds its
/// videos now, and can hold notes and tests later.
class FolderScreen extends StatelessWidget {
  const FolderScreen({
    super.key,
    required this.title,
    required this.module,
    required this.items,
  });
  final String title;
  final ModuleKind module;
  final List<ContentItem> items;

  @override
  Widget build(BuildContext context) {
    final folders = <String, List<ContentItem>>{};
    for (final c in items) {
      folders
          .putIfAbsent(c.folder.isEmpty ? 'Other' : c.folder, () => [])
          .add(c);
    }
    final names = folders.keys.toList()..sort(byModuleNumber);
    return Scaffold(
      backgroundColor: K.cream,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              child: Row(
                children: [
                  SquareButton(
                    icon: Icons.arrow_back,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(title, style: K.serifStyle(22))),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                children: [
                  for (final f in names)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InkBox(
                        padding: EdgeInsets.zero,
                        child: ExpansionTile(
                          key: Key('folder_$f'),
                          shape: const Border(),
                          leading: const Icon(Icons.folder, color: K.sun),
                          title: Text(
                            f,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          subtitle: Text('${folders[f]!.length} item(s)'),
                          children: [
                            for (final c in folders[f]!)
                              ListTile(
                                leading: ModuleIcon(
                                  moduleIcon(module),
                                  color: moduleColor(module),
                                ),
                                title: Text(c.title),
                                subtitle: c.subtitle.isEmpty
                                    ? null
                                    : Text(c.subtitle),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => ContentScreen(item: c),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Sorts "1.2 …" before "1.10 …".
int byModuleNumber(String a, String b) {
  List<int> n(String s) => (RegExp(r'^[\d.]+').stringMatch(s) ?? '')
      .split('.')
      .where((x) => x.isNotEmpty)
      .map(int.parse)
      .toList();
  final x = n(a), y = n(b);
  for (var i = 0; i < x.length && i < y.length; i++) {
    if (x[i] != y[i]) return x[i] - y[i];
  }
  return x.length != y.length ? x.length - y.length : a.compareTo(b);
}
