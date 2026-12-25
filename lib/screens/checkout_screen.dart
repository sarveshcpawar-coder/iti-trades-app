import 'dart:math';

import 'package:material_ui/material_ui.dart' hide Text;

import '../l10n/tr.dart';
import '../models/catalog.dart';
import '../models/content.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/layout.dart';

/// Shows the cart, the total and what the buyer gets, then pays.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _promo = TextEditingController();
  bool _paying = false;

  @override
  void dispose() {
    _promo.dispose();
    super.dispose();
  }

  Future<void> _pay() async {
    final app = AppScope.of(context);
    setState(() => _paying = true);
    final order = await app.checkout();
    if (!mounted) return;
    setState(() => _paying = false);
    if (order == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Payment did not go through. Nothing was charged.'),
        ),
      );
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => SuccessScreen(order: order)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final cart = app.cart;
    final total = app.cartTotal;
    return Scaffold(
      backgroundColor: K.cream,
      body: SafeArea(
        child: MaxWidth(
          width: 640,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
            children: [
              Row(
                children: [
                  SquareButton(
                    icon: Icons.arrow_back,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 14),
                  Expanded(child: Text('Checkout', style: K.serifStyle(32))),
                ],
              ),
              const SizedBox(height: 18),
              if (cart.isEmpty)
                const EmptyState(
                  art: 'vice',
                  title: 'Your cart is empty',
                  text: 'Pick a trade and add the Jumbo pack or a module.',
                ),
              for (final p in cart)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _ItemCard(
                    product: p,
                    price: app.prices.priceOf(p),
                    onRemove: cart.length > 1
                        ? () => app.removeFromCart(p)
                        : null,
                  ),
                ),
              if (cart.isNotEmpty) ...[
                const SizedBox(height: 4),
                const Text('WHAT YOU GET', style: K.label),
                const SizedBox(height: 8),
                for (final line in _whatYouGet(cart))
                  _Check(line.$1, ready: line.$2),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('promo'),
                        controller: _promo,
                        textCapitalization: TextCapitalization.characters,
                        decoration: InputDecoration(
                          hintText: tr(context, 'Have a promo code?'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 92,
                      child: InkButton(
                        label: 'Apply',
                        color: K.paper,
                        textColor: K.ink,
                        height: 52,
                        onPressed: () {
                          FocusScope.of(context).unfocus();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                _promo.text.trim().isEmpty
                                    ? 'Type a promo code first.'
                                    : 'That promo code is not valid.',
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                InkBox(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _Line('Price', rupees(total)),
                      const _Line('GST', 'included'),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Divider(color: K.muted, thickness: 1),
                      ),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Total',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 17,
                              ),
                            ),
                          ),
                          Text(
                            rupees(total),
                            key: const Key('total'),
                            style: K.serifStyle(30),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.lock, size: 15, color: K.saffron),
                    SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Free while the app is being tested',
                        style: TextStyle(color: K.muted, fontSize: 13),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: K.sun.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Text(
                    'Testing period: no money is taken. Tap Unlock to open '
                    'these items free. Prices apply after launch.',
                    style: TextStyle(fontSize: 13, color: K.ink),
                  ),
                ),
                const SizedBox(height: 22),
                InkButton(
                  key: const Key('pay'),
                  label: _paying ? 'Please wait…' : 'Unlock free →',
                  height: 60,
                  onPressed: _paying ? null : _pay,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// One line per module bought, with whether it has content yet.
  List<(String, bool)> _whatYouGet(List<Product> cart) {
    final out = <(String, bool)>[];
    for (final p in cart) {
      final t = tradeById(p.tradeId);
      final years = p.scope == YearScope.both
          ? 'both years'
          : (t.years == 1 ? '' : p.scope.title.toLowerCase());
      for (final m in p.isJumbo ? ModuleKind.values : [p.module!]) {
        final ready = hasContent(t.id, m, p.scope);
        final who = cart.length > 1 ? '${t.name} ' : '';
        final tail = ready
            ? (years.isEmpty ? '' : ' · $years')
            : ' · coming soon, free';
        out.add(('$who${m.title}$tail', ready));
      }
    }
    return out;
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({required this.product, required this.price, this.onRemove});
  final Product product;
  final int price;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) => InkBox(
    padding: const EdgeInsets.all(12),
    child: Row(
      children: [
        TradeTile(tradeById(product.tradeId), size: 86),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(productTitle(product), style: K.serifStyle(19)),
              const SizedBox(height: 2),
              Text(
                productSubtitle(product),
                style: const TextStyle(color: K.muted, fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(rupees(price), style: K.serifStyle(24)),
            ],
          ),
        ),
        if (onRemove != null)
          IconButton(
            tooltip: tr(context, 'Remove'),
            onPressed: onRemove,
            icon: const Icon(Icons.close, color: K.muted),
          ),
      ],
    ),
  );
}

class _Check extends StatelessWidget {
  const _Check(this.text, {required this.ready});
  final String text;
  final bool ready;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: ready ? K.lime : K.paper,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: K.ink, width: 2),
          ),
          child: Icon(
            ready ? Icons.check : Icons.schedule,
            size: 16,
            color: K.ink,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: ready ? K.ink : K.muted,
            ),
          ),
        ),
      ],
    ),
  );
}

class _Line extends StatelessWidget {
  const _Line(this.a, this.b);
  final String a;
  final String b;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Expanded(child: Text(a, style: const TextStyle(fontSize: 15))),
        Text(b, style: const TextStyle(fontSize: 15)),
      ],
    ),
  );
}

/// The green "it's yours" screen after paying.
class SuccessScreen extends StatelessWidget {
  const SuccessScreen({super.key, required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final first = order.items.first;
    final what = order.items.length > 1
        ? '${order.items.length} items'
        : first.isJumbo
        ? '${tradeById(first.tradeId).name} Jumbo'
        : first.module!.title;
    void home(int tab) {
      app.showTab(tab);
      Navigator.of(context).popUntil((r) => r.isFirst);
    }

    return Scaffold(
      backgroundColor: K.green,
      body: Stack(
        children: [
          const Positioned.fill(child: CustomPaint(painter: GridPainter())),
          const Positioned.fill(child: CustomPaint(painter: _Confetti())),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 20, 22, 16),
              child: Column(
                children: [
                  const Spacer(),
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      TradeTile(
                        tradeById(first.tradeId),
                        size: 210,
                        angle: -0.05,
                      ),
                      const Positioned(
                        right: -26,
                        top: -18,
                        child: Sticker('UNLOCKED 🔓', angle: 0.1),
                      ),
                    ],
                  ),
                  const SizedBox(height: 26),
                  Text(
                    what,
                    textAlign: TextAlign.center,
                    style: K.serifStyle(34, color: Colors.white),
                  ),
                  Text(
                    'is yours!',
                    key: const Key('success'),
                    style: K.serifStyle(34, color: K.sun),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'सर्व मॉड्यूल्स आता तुमच्या लायब्ररीत आहेत',
                    textAlign: TextAlign.center,
                    style: K.mrStyle(17, color: Colors.white),
                  ),
                  const SizedBox(height: 20),
                  InkBox(
                    shadow: 5,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        const _Line('Paid', 'Free (testing)'),
                        _Line('Order', order.id),
                        _Line('Date', shortDate(order.date)),
                      ],
                    ),
                  ),
                  const Spacer(),
                  InkButton(
                    key: const Key('openLibrary'),
                    label: 'Open my library',
                    color: K.sun,
                    textColor: K.ink,
                    onPressed: () => home(2),
                  ),
                  const SizedBox(height: 12),
                  InkButton(
                    label: 'Back to trades',
                    color: K.green,
                    textColor: Colors.white,
                    onPressed: () => home(0),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Confetti extends CustomPainter {
  const _Confetti();

  @override
  void paint(Canvas canvas, Size size) {
    final r = Random(7);
    const colors = [K.sun, K.pink, K.sky, K.lime, K.lilac, K.saffron];
    for (var i = 0; i < 40; i++) {
      final x = r.nextDouble() * size.width;
      final y = r.nextDouble() * size.height * 0.45;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(r.nextDouble() * pi);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-6, -3, 12, 6),
          const Radius.circular(2),
        ),
        Paint()..color = colors[i % colors.length],
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
