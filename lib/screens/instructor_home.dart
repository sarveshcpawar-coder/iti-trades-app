import 'package:material_ui/material_ui.dart';

import '../models/catalog.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'module_screen.dart';
import 'trade_screen.dart';

/// Instructor home with three tabs: all trades, my library, profile.
class InstructorHome extends StatefulWidget {
  const InstructorHome({super.key});

  @override
  State<InstructorHome> createState() => _InstructorHomeState();
}

class _InstructorHomeState extends State<InstructorHome> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: const [_TradesTab(), _LibraryTab(), ProfileTab()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded, color: Brand.saffron),
            label: 'Trades',
          ),
          NavigationDestination(
            icon: Icon(Icons.collections_bookmark_outlined),
            selectedIcon: Icon(
              Icons.collections_bookmark,
              color: Brand.saffron,
            ),
            label: 'My library',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: Brand.saffron),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _TradesTab extends StatelessWidget {
  const _TradesTab();

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final first = (app.user?.name ?? '').split(' ').first;
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: HomeHeader(
            greeting: 'नमस्कार, $first',
            title: 'All trades',
            child: const _OfferBanner(),
          ),
        ),
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: SectionTitle('Choose your trade', 'तुमचा व्यवसाय निवडा'),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          sliver: SliverGrid.extent(
            maxCrossAxisExtent: 220,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.0,
            children: [
              for (final trade in trades)
                _TradeCard(
                  trade: trade,
                  owned:
                      trade.ready &&
                      trade.scopes
                          .expand((s) => s.years)
                          .any(
                            (y) => app.entitlements.openCount(trade.id, y) > 0,
                          ),
                  onTap: () {
                    if (!trade.ready) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${trade.name} is coming soon')),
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
      ],
    );
  }
}

class _OfferBanner extends StatelessWidget {
  const _OfferBanner();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Brand.navy.withValues(alpha: 0.12),
          blurRadius: 20,
          offset: const Offset(0, 6),
        ),
      ],
    ),
    child: const Row(
      children: [
        IconTile(Icons.workspace_premium, color: Brand.saffron, size: 52),
        SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Jumbo kit: everything for one trade',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
              ),
              Text(
                'Lessons, lesson & demo plans, mock papers and digital '
                'lab. Save over 20%.',
                style: TextStyle(color: Brand.muted, fontSize: 13.5),
              ),
            ],
          ),
        ),
      ],
    ),
  );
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
    final color = Brand.tradeColors[trade.id] ?? Brand.navy;
    final prices = AppScope.of(context).prices;
    final from = prices.modules.values
        .map((p) => p.oneYear)
        .reduce((a, b) => a < b ? a : b);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Opacity(
          opacity: trade.ready ? 1 : 0.6,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconTile(tradeIcon(trade.icon), color: color, size: 50),
                    const Spacer(),
                    if (owned)
                      const Icon(Icons.verified, color: Brand.green, size: 22),
                  ],
                ),
                const Spacer(),
                Text(
                  trade.name,
                  maxLines: 2,
                  style: const TextStyle(
                    fontSize: 17,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  trade.nameMr,
                  style: const TextStyle(color: Brand.muted, fontSize: 13.5),
                ),
                const SizedBox(height: 8),
                if (!trade.ready)
                  const Pill(
                    'Coming soon',
                    color: Brand.muted,
                    bg: Color(0xFFEEF1F6),
                  )
                else if (owned)
                  const Pill(
                    'Unlocked',
                    color: Brand.green,
                    bg: Brand.greenSoft,
                  )
                else
                  Pill(
                    '${trade.years == 1 ? '1 yr' : '2 yrs'} · from ${rupees(from)}',
                    color: Brand.saffron,
                    bg: Brand.saffronSoft,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Everything the instructor has unlocked, ready to open.
class _LibraryTab extends StatelessWidget {
  const _LibraryTab();

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final items = <(Trade, ModuleKind)>[
      for (final t in trades)
        for (final m in ModuleKind.values)
          if ([for (var y = 1; y <= t.years; y++) y]
              .any((y) => app.entitlements.canOpen(t.id, m, y)))
            (t, m),
    ];
    return CustomScrollView(
      slivers: [
        const SliverToBoxAdapter(
          child: HomeHeader(greeting: 'माझे साहित्य', title: 'My library'),
        ),
        if (items.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: Icons.collections_bookmark_outlined,
              title: 'Nothing unlocked yet',
              text:
                  'Open a trade from the Trades tab and buy the Jumbo kit '
                  'or a single module. It will appear here.',
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList.separated(
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final (trade, m) = items[i];
                return ModuleCard(
                  module: m,
                  title: m.title,
                  subtitle: trade.name,
                  trailing: const Pill(
                    'Open',
                    color: Brand.green,
                    bg: Brand.greenSoft,
                    icon: Icons.lock_open,
                  ),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ModuleScreen(trade: trade, module: m),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

IconData tradeIcon(String key) => switch (key) {
  'plumbing' => Icons.plumbing,
  'work' => Icons.work,
  'build' => Icons.build,
  'electrical_services' => Icons.electrical_services,
  'computer' => Icons.computer,
  'local_fire_department' => Icons.local_fire_department,
  _ => Icons.handyman,
};
