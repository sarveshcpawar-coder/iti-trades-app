import 'package:material_ui/material_ui.dart';

import '../models/catalog.dart';
import '../models/content.dart';
import '../state/app_state.dart';
import '../theme.dart';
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
    final years = [for (var y = 1; y <= trade.years; y++) y];
    final children = <Widget>[];
    for (final y in years) {
      if (trade.years > 1) {
        children.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 10, 2, 8),
            child: Text(
              'Year $y',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
          ),
        );
      }
      if (!app.entitlements.canOpen(trade.id, module, y)) {
        children.add(
          ModuleCard(
            module: module,
            icon: Icons.lock,
            title: trade.years == 1 ? 'Full course' : 'Year $y',
            subtitle: 'Locked. Tap to buy.',
            trailing: const Icon(Icons.chevron_right, color: Brand.muted),
            onTap: () => showBuySheet(
              context,
              Product.module(
                trade.id,
                module,
                y == 1 ? YearScope.year1 : YearScope.year2,
              ),
            ),
          ),
        );
      } else if (contentFor(trade.id, module, y).isEmpty) {
        children.add(
          ModuleCard(
            module: module,
            icon: Icons.hourglass_top,
            title: 'Coming in the next update',
            subtitle:
                'You already own this. It will appear here automatically.',
            trailing: const SizedBox.shrink(),
          ),
        );
      } else {
        for (final c in contentFor(trade.id, module, y)) {
          children.add(
            ModuleCard(
              module: module,
              icon: c.isPdf ? Icons.picture_as_pdf : Icons.play_circle_fill,
              title: c.title,
              subtitle: c.subtitle.isEmpty ? 'Tap to open' : c.subtitle,
              trailing: const Icon(Icons.chevron_right, color: Brand.muted),
              onTap: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => ContentScreen(item: c))),
            ),
          );
        }
      }
      children.add(const SizedBox(height: 10));
    }
    return Scaffold(
      appBar: mainBar(context, module.title, subtitle: trade.name),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: children,
      ),
    );
  }
}

/// Full-screen view of one lesson page or document.
class ContentScreen extends StatelessWidget {
  const ContentScreen({super.key, required this.item});
  final ContentItem item;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          item.title,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 16),
        ),
        toolbarHeight: 48,
      ),
      body: SafeArea(
        child: item.isPdf
            ? PdfView(asset: item.asset, title: item.title)
            : HtmlView(asset: item.asset),
      ),
    );
  }
}
