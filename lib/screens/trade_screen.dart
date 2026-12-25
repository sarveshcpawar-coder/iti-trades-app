import 'package:material_ui/material_ui.dart' hide Text;

import '../l10n/tr.dart';
import '../models/catalog.dart';
import '../models/content.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/layout.dart';
import 'checkout_screen.dart';
import 'content_screen.dart';

/// One trade: pick the year, then buy the Jumbo or single modules.
class TradeScreen extends StatefulWidget {
  const TradeScreen({super.key, required this.trade});
  final Trade trade;

  @override
  State<TradeScreen> createState() => _TradeScreenState();
}

class _TradeScreenState extends State<TradeScreen> {
  late YearScope _scope = widget.trade.scopes.last;

  Trade get t => widget.trade;

  void _checkout() =>
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const CheckoutScreen()));

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final cart = app.cart;
    final wide = isWide(context);
    final Widget jumbo = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: _JumboCard(
        trade: t,
        scope: _scope,
        onBuy: () {
          app.addToCart(Product.jumbo(t.id, _scope));
          _checkout();
        },
      ),
    );
    final modules = <Widget>[
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22),
        child: Row(
          children: [
            const Expanded(
              child: Text('OR BUY SINGLE MODULES', style: K.label),
            ),
            Text(
              _scope == YearScope.both ? 'both years ↓' : 'per year ↓',
              style: const TextStyle(
                fontFamily: K.hand,
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: K.saffron,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 10),
      for (final m in ModuleKind.values)
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: _ModuleRow(trade: t, module: m, scope: _scope),
        ),
      const SizedBox(height: 6),
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 28),
        child: Text(
          'Prices include GST. Pay once, keep it: no yearly '
          'rebuying.',
          textAlign: TextAlign.center,
          style: TextStyle(color: K.muted, fontSize: 13),
        ),
      ),
    ];
    return Scaffold(
      backgroundColor: K.cream,
      body: ListView(
        padding: EdgeInsets.only(bottom: cart.isEmpty ? 30 : 120),
        children: [
          _Header(trade: t),
          MaxWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 18, 22, 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(t.name, style: K.serifStyle(36)),
                            const SizedBox(height: 4),
                            Text(
                              '${t.nameMr} · ${t.nsqf} · '
                              '${t.years == 1 ? '1 year' : '${t.years} years'}',
                              style: K.mrStyle(16, color: K.green),
                            ),
                          ],
                        ),
                      ),
                      if (t.scopes.length > 1)
                        _ScopeSwitch(
                          value: _scope,
                          onChanged: (s) => setState(() => _scope = s),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                if (wide)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: jumbo),
                        Expanded(child: Column(children: modules)),
                      ],
                    ),
                  )
                else ...[
                  jumbo,
                  const SizedBox(height: 24),
                  ...modules,
                ],
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: cart.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
                child: MaxWidth(
                  width: 640,
                  child: InkButton(
                    key: const Key('cartBar'),
                    label:
                        '${cart.length} in cart · ${rupees(app.cartTotal)}  ·  Checkout →',
                    onPressed: _checkout,
                  ),
                ),
              ),
            ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.trade});
  final Trade trade;

  @override
  Widget build(BuildContext context) => Container(
    color: K.green,
    child: Stack(
      children: [
        const Positioned.fill(child: CustomPaint(painter: GridPainter())),
        SafeArea(
          bottom: false,
          child: MaxWidth(
            child: SizedBox(
              height: 200,
              child: Stack(
                children: [
                  Positioned(
                    left: 8,
                    top: 36,
                    bottom: 6,
                    width: 190,
                    child: Opacity(
                      opacity: 0.95,
                      child: Art(
                        trade.id == 'electrician' ? 'circuit' : 'blueprint',
                      ),
                    ),
                  ),
                  Positioned(
                    right: 22,
                    top: 26,
                    child: TradeTile(trade, size: 148, angle: 0.06),
                  ),
                  Positioned(
                    left: 16,
                    top: 10,
                    child: SquareButton(
                      icon: Icons.arrow_back,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _ScopeSwitch extends StatelessWidget {
  const _ScopeSwitch({required this.value, required this.onChanged});
  final YearScope value;
  final ValueChanged<YearScope> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: K.paper,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: K.ink, width: 2),
    ),
    clipBehavior: Clip.antiAlias,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final s in YearScope.values)
          GestureDetector(
            key: Key('scope_${s.id}'),
            onTap: () => onChanged(s),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: s == value ? K.ink : null,
                border: s == YearScope.values.last
                    ? null
                    : const Border(right: BorderSide(color: K.ink, width: 2)),
              ),
              child: Text(
                s.short,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13.5,
                  color: s == value ? Colors.white : K.ink,
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class _JumboCard extends StatelessWidget {
  const _JumboCard({
    required this.trade,
    required this.scope,
    required this.onBuy,
  });
  final Trade trade;
  final YearScope scope;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final prices = app.prices;
    final p = Product.jumbo(trade.id, scope);
    final full = prices.priceOf(p);
    final owned = app.entitlements.covers(p);
    final price = owned ? full : app.priceFor(p);
    // Part of it is owned: only the other year is charged.
    final partly = price < full;
    final save = prices.singlesTotal(scope) - full;
    final ready = ModuleKind.values
        .where((m) => hasContent(trade.id, m, scope))
        .length;
    final sellable = ready > 0 && !owned;
    final other = switch (scope) {
      _ when partly => 'You own one year: pay only for the other',
      YearScope.both => 'One year only: ${rupees(prices.jumboOneYear)}',
      _ when trade.years == 2 => 'Both years: ${rupees(prices.jumboBothYears)}',
      _ => 'Pay once · no yearly rebuying',
    };
    final note = owned
        ? 'You own this pack'
        : ready == 0
        ? 'Content for this trade is coming soon'
        : ready < ModuleKind.values.length
        ? '$ready of ${ModuleKind.values.length} ready now · '
              'the rest added free'
        : null;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: InkBox(
            color: K.green,
            shadow: 6,
            padding: const EdgeInsets.fromLTRB(18, 24, 14, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Jumbo pack',
                            style: K.serifStyle(26, color: Colors.white),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'All ${ModuleKind.values.length} modules · '
                            '${scopeText(trade, scope)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            other,
                            style: const TextStyle(
                              color: K.lime,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          rupees(price),
                          key: const Key('jumboPrice'),
                          style: K.serifStyle(30, color: K.sun),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: 92,
                          child: InkButton(
                            key: const Key('buyJumbo'),
                            label: owned ? 'Owned' : 'Buy',
                            height: 46,
                            onPressed: sellable ? onBuy : null,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                if (note != null) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(
                        owned ? Icons.verified : Icons.info_outline,
                        size: 16,
                        color: K.mint,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          note,
                          style: const TextStyle(
                            color: K.mint,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        Positioned(
          left: 22,
          top: 0,
          child: Sticker('Best value · save ${rupees(save)}'),
        ),
      ],
    );
  }
}

class _ModuleRow extends StatelessWidget {
  const _ModuleRow({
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
    final p = Product.module(trade.id, module, scope);
    final ready = hasContent(trade.id, module, scope);
    final owned = app.entitlements.covers(p);
    final inCart = app.inCart(p);
    final Widget action;
    if (owned && ready) {
      action = _SmallButton(
        key: Key('module_${module.id}'),
        label: 'Open',
        color: K.mint,
        onTap: () => openModule(context, trade.id, module, scope.years),
      );
    } else if (!ready) {
      action = Container(
        key: Key('module_${module.id}'),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: K.muted, width: 1.5),
        ),
        child: const Text(
          'Soon',
          style: TextStyle(
            color: K.muted,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      );
    } else if (inCart) {
      action = _SmallButton(
        key: Key('module_${module.id}'),
        label: '✓ Added',
        color: K.paper,
        onTap: () => app.removeFromCart(p),
      );
    } else {
      action = _SmallButton(
        key: Key('module_${module.id}'),
        label: '+ Add',
        color: K.sun,
        onTap: () => app.addToCart(p),
      );
    }
    return InkBox(
      shadow: 0,
      padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
      child: Opacity(
        opacity: ready ? 1 : 0.6,
        child: Row(
          children: [
            ModuleIcon(
              moduleIcon(module),
              color: moduleColor(module),
              size: 44,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    module.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    ready || owned ? module.subtitle : 'Coming soon',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: K.muted, fontSize: 13),
                  ),
                ],
              ),
            ),
            if (!owned) Text(rupees(app.priceFor(p)), style: K.serifStyle(18)),
            const SizedBox(width: 8),
            action,
          ],
        ),
      ),
    );
  }
}

class _SmallButton extends StatelessWidget {
  const _SmallButton({
    super.key,
    required this.label,
    required this.color,
    required this.onTap,
  });
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: K.ink, width: 2),
      ),
      child: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
      ),
    ),
  );
}
