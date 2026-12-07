import 'package:material_ui/material_ui.dart';

import '../models/catalog.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'trade_screen.dart';

/// Content of one module, year by year. Locked years offer a purchase.
/// The real lessons, documents, papers and lab are added in the next step.
class ModuleScreen extends StatelessWidget {
  const ModuleScreen({super.key, required this.trade, required this.module});
  final Trade trade;
  final ModuleKind module;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final years = [for (var y = 1; y <= trade.years; y++) y];
    return Scaffold(
      appBar: mainBar(context, '${trade.name} · ${module.title}'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final y in years)
            Card(
              child: ListTile(
                leading: Icon(
                  app.entitlements.canOpen(trade.id, module, y)
                      ? Icons.menu_book
                      : Icons.lock,
                  size: 32,
                ),
                title: Text(trade.years == 1 ? 'Full course' : 'Year $y'),
                subtitle: Text(
                  app.entitlements.canOpen(trade.id, module, y)
                      ? 'Unlocked. Lessons will appear here in the next update.'
                      : 'Locked. Tap to buy.',
                ),
                onTap: app.entitlements.canOpen(trade.id, module, y)
                    ? null
                    : () => showBuySheet(
                        context,
                        Product.module(
                          trade.id,
                          module,
                          y == 1 ? YearScope.year1 : YearScope.year2,
                        ),
                      ),
              ),
            ),
        ],
      ),
    );
  }
}
