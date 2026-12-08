import 'package:material_ui/material_ui.dart';

import '../models/catalog.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'instructor_home.dart' show tradeIcon;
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
    final jumbo = Product.jumbo(trade.id, _scope);
    final singlesTotal = ModuleKind.values
        .map((m) => app.prices.priceOf(Product.module(trade.id, m, _scope)))
        .reduce((a, b) => a + b);
    final jumboPrice = app.prices.priceOf(jumbo);
    final saving = ((singlesTotal - jumboPrice) * 100 / singlesTotal).round();
    final color = Brand.tradeColors[trade.id] ?? Brand.navy;

    return Scaffold(
      appBar: mainBar(context, trade.name, subtitle: trade.nameMr),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Row(
            children: [
              IconTile(tradeIcon(trade.icon), color: color, size: 56),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${trade.name} teaching kit',
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'CTS · NSQF · ${trade.years == 1 ? '1-year trade' : '2-year course'}',
                      style: const TextStyle(color: Brand.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (trade.scopes.length > 1) ...[
            const Text(
              'Pick year',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final s in trade.scopes)
                  ChoiceChip(
                    label: Text(s.title),
                    selected: _scope == s,
                    showCheckmark: false,
                    selectedColor: Brand.navy,
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: _scope == s ? Colors.white : Brand.ink,
                    ),
                    side: const BorderSide(color: Brand.line),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(99),
                    ),
                    onSelected: (_) => setState(() => _scope = s),
                  ),
              ],
            ),
            const SizedBox(height: 16),
          ],
          _JumboCard(
            product: jumbo,
            price: jumboPrice,
            singlesTotal: singlesTotal,
            saving: saving,
            owned: app.entitlements.covers(jumbo),
          ),
          const SizedBox(height: 22),
          const SectionTitle('Or buy single modules', 'एक-एक मॉड्यूल घ्या'),
          const SizedBox(height: 10),
          for (final m in ModuleKind.values) ...[
            _ModuleTile(trade: trade, module: m, scope: _scope),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 8),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock, size: 15, color: Brand.muted),
              SizedBox(width: 6),
              Text(
                'Prices include GST · Secure payment by Google Play',
                style: TextStyle(color: Brand.muted, fontSize: 12.5),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _JumboCard extends StatelessWidget {
  const _JumboCard({
    required this.product,
    required this.price,
    required this.singlesTotal,
    required this.saving,
    required this.owned,
  });
  final Product product;
  final int price;
  final int singlesTotal;
  final int saving;
  final bool owned;

  @override
  Widget build(BuildContext context) {
    Widget tick(String s) => Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          const Icon(Icons.check_circle, size: 18, color: Brand.saffron),
          const SizedBox(width: 8),
          Expanded(
            child: Text(s, style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Brand.navySoft, Brand.navyDeep],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Brand.navy.withValues(alpha: 0.25),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Pill(
                'BEST VALUE',
                color: Colors.white,
                bg: Brand.saffron,
                icon: Icons.star,
              ),
              const Spacer(),
              Text(
                'Save $saving%',
                style: const TextStyle(
                  color: Brand.saffron,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Jumbo kit · all 4 modules',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            product.scope.title,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.75)),
          ),
          const SizedBox(height: 12),
          tick('Interactive lessons for projector or tablet'),
          tick('Lesson plans, demo plans and split-up'),
          tick('Chapter-wise mock papers with answer key'),
          tick('Digital lab practicals'),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                rupees(price),
                key: const Key('jumboPrice'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  height: 1,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 10),
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Text(
                  rupees(singlesTotal),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    decoration: TextDecoration.lineThrough,
                    decorationColor: Colors.white.withValues(alpha: 0.6),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (owned)
            const Pill(
              'You own this',
              color: Colors.white,
              bg: Brand.green,
              icon: Icons.check_circle,
            )
          else
            FilledButton.icon(
              key: const Key('buyJumbo'),
              onPressed: () => showBuySheet(context, product),
              icon: const Icon(Icons.shopping_bag),
              label: Text('Buy Jumbo ${rupees(price)}'),
            ),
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
    return ModuleCard(
      key: Key('module_${module.id}'),
      module: module,
      title: module.title,
      subtitle: module.subtitle,
      trailing: ownedAll
          ? const Pill(
              'Open',
              color: Brand.green,
              bg: Brand.greenSoft,
              icon: Icons.lock_open,
            )
          : Pill(
              rupees(app.prices.priceOf(product)),
              color: Brand.navy,
              bg: const Color(0xFFE8EEF8),
              icon: Icons.lock,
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
    );
  }
}

/// Asks the user to confirm a purchase. In the test version it unlocks for
/// free; the Play Store build will hand this to Google Play.
Future<void> showBuySheet(BuildContext context, Product p) {
  final app = AppScope.of(context);
  final trade = tradeById(p.tradeId);
  return showModalBottomSheet(
    context: context,
    backgroundColor: Colors.white,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                IconTile(
                  p.isJumbo ? Icons.workspace_premium : moduleIcon(p.module!),
                  color: p.isJumbo
                      ? Brand.saffron
                      : (Brand.moduleColors[p.module!.id] ?? Brand.navy),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${trade.name}: ${p.isJumbo ? 'Jumbo kit' : p.module!.title}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        p.scope.title,
                        style: const TextStyle(color: Brand.muted),
                      ),
                    ],
                  ),
                ),
                Text(
                  rupees(app.prices.priceOf(p)),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Brand.navy,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Brand.saffronSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Test version: this unlocks for free. In the Play Store '
                'app, Google Play takes the payment by UPI or card.',
                style: TextStyle(fontSize: 13.5),
              ),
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
    ),
  );
}
