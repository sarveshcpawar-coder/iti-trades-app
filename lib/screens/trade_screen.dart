import 'package:material_ui/material_ui.dart';

import '../models/catalog.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'module_screen.dart';

/// One trade: pick the year, see the Jumbo and single-module price tags,
/// buy, or open what is already unlocked.
class TradeScreen extends StatefulWidget {
  const TradeScreen({super.key, required this.trade});
  final Trade trade;

  @override
  State<TradeScreen> createState() => _TradeScreenState();
}

class _TradeScreenState extends State<TradeScreen> {
  late YearScope _scope = widget.trade.scopes.last;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final trade = widget.trade;
    final t = Theme.of(context);
    final jumbo = Product.jumbo(trade.id, _scope);
    final singlesTotal = ModuleKind.values
        .map((m) => app.prices.priceOf(Product.module(trade.id, m, _scope)))
        .reduce((a, b) => a + b);
    final jumboPrice = app.prices.priceOf(jumbo);
    final saving = ((singlesTotal - jumboPrice) * 100 / singlesTotal).round();

    return Scaffold(
      appBar: mainBar(context, trade.name),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (trade.scopes.length > 1) ...[
            Text('Pick year', style: t.textTheme.titleMedium),
            const SizedBox(height: 8),
            SegmentedButton<YearScope>(
              segments: [
                for (final s in trade.scopes)
                  ButtonSegment(value: s, label: Text(s.title)),
              ],
              selected: {_scope},
              onSelectionChanged: (s) => setState(() => _scope = s.first),
            ),
          ] else
            Text('1-year trade', style: t.textTheme.titleMedium),
          const SizedBox(height: 16),
          Card(
            color: t.colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Jumbo: all 4 modules',
                          style: t.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        rupees(jumboPrice),
                        key: const Key('jumboPrice'),
                        style: t.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: t.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_scope.title} · Save $saving% against buying '
                    'singly (${rupees(singlesTotal)})',
                  ),
                  const SizedBox(height: 12),
                  app.entitlements.covers(jumbo)
                      ? const Chip(
                          avatar: Icon(Icons.check_circle, color: Colors.green),
                          label: Text('You own this'),
                        )
                      : FilledButton.icon(
                          key: const Key('buyJumbo'),
                          onPressed: () => showBuySheet(context, jumbo),
                          icon: const Icon(Icons.shopping_cart),
                          label: Text('Buy Jumbo ${rupees(jumboPrice)}'),
                        ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Or buy single modules', style: t.textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final m in ModuleKind.values)
            _ModuleTile(trade: trade, module: m, scope: _scope),
        ],
      ),
    );
  }
}

class _ModuleTile extends StatelessWidget {
  const _ModuleTile({
    required this.trade,
    required this.module,
    required this.scope,
  });
  final Trade trade;
  final ModuleKind module;
  final YearScope scope;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final product = Product.module(trade.id, module, scope);
    final open = scope.years.any(
      (y) => app.entitlements.canOpen(trade.id, module, y),
    );
    final ownedAll = app.entitlements.covers(product);
    return Card(
      child: ListTile(
        key: Key('module_${module.id}'),
        leading: Icon(
          open ? Icons.lock_open : Icons.lock,
          color: open ? Colors.green : Colors.grey,
        ),
        title: Text(module.title),
        subtitle: Text(module.subtitle),
        trailing: ownedAll
            ? const Text('Open')
            : Text(
                rupees(app.prices.priceOf(product)),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
        onTap: () {
          if (open) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ModuleScreen(trade: trade, module: module),
              ),
            );
          } else {
            showBuySheet(context, product);
          }
        },
      ),
    );
  }
}

/// Asks the user to confirm a purchase. In the preview it unlocks for free;
/// the Play Store build will hand this to Google Play.
Future<void> showBuySheet(BuildContext context, Product p) {
  final app = AppScope.of(context);
  final trade = tradeById(p.tradeId);
  return showModalBottomSheet(
    context: context,
    builder: (ctx) => Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${trade.name}: ${p.isJumbo ? 'Jumbo (all 4 modules)' : p.module!.title}',
            style: Theme.of(ctx).textTheme.titleLarge,
          ),
          Text('${p.scope.title} · ${rupees(app.prices.priceOf(p))} incl. GST'),
          const SizedBox(height: 12),
          const Text(
            'Preview: this unlocks for free so you can test. In the '
            'Play Store app, Google Play takes the payment by UPI or card.',
          ),
          const SizedBox(height: 16),
          FilledButton(
            key: const Key('confirmBuy'),
            onPressed: () async {
              await app.buy(p);
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: const Text('Unlock (test, no payment)'),
          ),
        ],
      ),
    ),
  );
}
