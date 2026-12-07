import 'package:material_ui/material_ui.dart';

import '../models/catalog.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'trade_screen.dart';

/// Instructor home: all trades. Ready trades open; others say "coming soon".
class InstructorHome extends StatelessWidget {
  const InstructorHome({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final t = Theme.of(context);
    return Scaffold(
      appBar: mainBar(context, 'All trades'),
      body: Column(
        children: [
          const PreviewBanner(),
          Expanded(
            child: GridView.extent(
              padding: const EdgeInsets.all(16),
              maxCrossAxisExtent: 240,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.75,
              children: [
                for (final trade in trades)
                  _TradeCard(
                    trade: trade,
                    owned:
                        trade.ready &&
                        trade.scopes
                            .expand((s) => s.years)
                            .any(
                              (y) =>
                                  app.entitlements.openCount(trade.id, y) > 0,
                            ),
                    onTap: () {
                      if (!trade.ready) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${trade.name} is coming soon'),
                          ),
                        );
                        return;
                      }
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => TradeScreen(trade: trade),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(
              'More trades are added every month.',
              style: t.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _TradeCard extends StatelessWidget {
  const _TradeCard({
    required this.trade,
    required this.owned,
    required this.onTap,
  });
  final Trade trade;
  final bool owned;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final prices = AppScope.of(context).prices;
    return Opacity(
      opacity: trade.ready ? 1 : 0.55,
      child: Card(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: trade.ready ? t.colorScheme.primary : Colors.black12,
            width: trade.ready ? 2 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _icons[trade.icon] ?? Icons.handyman,
                  size: 48,
                  color: t.colorScheme.primary,
                ),
                const SizedBox(height: 8),
                Text(
                  trade.name,
                  textAlign: TextAlign.center,
                  style: t.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(trade.nameMr, style: t.textTheme.bodySmall),
                const SizedBox(height: 6),
                Text(
                  !trade.ready
                      ? 'Coming soon'
                      : owned
                      ? 'Unlocked'
                      : '${trade.years == 1 ? '1 year' : '2 years'} · from ${rupees(prices.modules.values.map((p) => p.oneYear).reduce((a, b) => a < b ? a : b))}',
                  textAlign: TextAlign.center,
                  style: t.textTheme.labelMedium?.copyWith(
                    color: owned
                        ? Colors.green.shade700
                        : t.colorScheme.secondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

const _icons = <String, IconData>{
  'plumbing': Icons.plumbing,
  'work': Icons.work,
  'build': Icons.build,
  'electrical_services': Icons.electrical_services,
  'computer': Icons.computer,
  'local_fire_department': Icons.local_fire_department,
};
