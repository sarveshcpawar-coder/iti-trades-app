import 'package:material_ui/material_ui.dart';

import '../models/catalog.dart';
import '../models/content.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/html_view.dart';
import '../widgets/pdf_view.dart';
import 'trade_screen.dart';

/// Content of one module, year by year. Locked years offer a purchase.
class ModuleScreen extends StatelessWidget {
  const ModuleScreen({super.key, required this.trade, required this.module});
  final Trade trade;
  final ModuleKind module;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final t = Theme.of(context);
    final years = [for (var y = 1; y <= trade.years; y++) y];
    return Scaffold(
      appBar: mainBar(context, '${trade.name} · ${module.title}'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final y in years) ...[
            if (trade.years > 1)
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 12, 4, 6),
                child: Text('Year $y', style: t.textTheme.titleMedium),
              ),
            if (!app.entitlements.canOpen(trade.id, module, y))
              Card(
                child: ListTile(
                  leading: const Icon(Icons.lock, size: 32),
                  title: Text(trade.years == 1 ? 'Full course' : 'Year $y'),
                  subtitle: const Text('Locked. Tap to buy.'),
                  onTap: () => showBuySheet(
                    context,
                    Product.module(
                      trade.id,
                      module,
                      y == 1 ? YearScope.year1 : YearScope.year2,
                    ),
                  ),
                ),
              )
            else if (contentFor(trade.id, module, y).isEmpty)
              const Card(
                child: ListTile(
                  leading: Icon(Icons.hourglass_top, size: 32),
                  title: Text('Coming in the next update'),
                  subtitle: Text(
                    'You already own this. It will appear here '
                    'automatically.',
                  ),
                ),
              )
            else
              for (final c in contentFor(trade.id, module, y))
                Card(
                  child: ListTile(
                    leading: Icon(
                      Icons.play_circle_fill,
                      size: 36,
                      color: t.colorScheme.primary,
                    ),
                    title: Text(c.title),
                    subtitle: const Text('Tap to open'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => ContentScreen(item: c)),
                    ),
                  ),
                ),
          ],
        ],
      ),
    );
  }
}

/// Full-screen view of one lesson page.
class ContentScreen extends StatelessWidget {
  const ContentScreen({super.key, required this.item});
  final ContentItem item;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(item.title, overflow: TextOverflow.ellipsis),
        toolbarHeight: 44,
      ),
      body: SafeArea(
        child: item.isPdf
            ? PdfView(asset: item.asset, title: item.title)
            : HtmlView(asset: item.asset),
      ),
    );
  }
}
