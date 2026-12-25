import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show SystemNavigator;
import 'package:material_ui/material_ui.dart' hide Text;

import '../l10n/tr.dart';
import '../models/catalog.dart';
import '../models/content.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/layout.dart';
import '../widgets/message.dart';
import 'trainee/home_tab.dart';
import 'trainee/lab_tab.dart';
import 'trainee/progress_tab.dart';
import 'trainee/videos_tab.dart';
import 'content_screen.dart';
import 'help_screens.dart' show openPlayStore;
import 'register/register_tab.dart';
import 'video_screen.dart';
import 'trade_screen.dart';

/// Tabs at the bottom: Trades, Library, Profile for instructors;
/// Practice and Profile for trainees.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.role});
  final Role role;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  bool _busy = false;

  Future<void> _loginAgain(AppState app) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    final problem = await app.loginAgain();
    if (mounted) setState(() => _busy = false);
    if (problem != null) {
      messenger.showSnackBar(SnackBar(content: Text(problem)));
    }
  }

  /// The phone's back button: first to the home tab, then asks before
  /// leaving the app.
  Future<void> _back(AppState app) async {
    if (app.homeTab != 0) {
      app.showTab(0);
      return;
    }
    final exit = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: K.cream,
        title: Text('Exit the app?', style: K.serifStyle(24)),
        content: const Text('Your work is saved.'),
        actions: [
          TextButton(
            key: const Key('exitApp'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Exit'),
          ),
          FilledButton(
            key: const Key('stayInApp'),
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Stay'),
          ),
        ],
      ),
    );
    if (exit == true) await SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return PopScope(
      canPop: kIsWeb,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back(app);
      },
      child: _tabs(context, app),
    );
  }

  Widget _tabs(BuildContext context, AppState app) {
    final instructor = widget.role == Role.instructor;
    final pages = instructor
        ? const [TradesTab(), RegisterTab(), LibraryTab(), ProfileTab()]
        : const [
            TraineeHomeTab(),
            TraineeVideosTab(),
            TraineeLabTab(),
            TraineeProgressTab(),
            ProfileTab(),
          ];
    final items = instructor
        ? const [
            NavItem(Icons.home_rounded, 'Trades'),
            NavItem(Icons.fact_check_rounded, 'Attendance'),
            NavItem(Icons.menu_book_rounded, 'Library'),
            NavItem(Icons.person_rounded, 'Profile'),
          ]
        : const [
            NavItem(Icons.home_rounded, 'Home'),
            NavItem(Icons.play_circle_outline_rounded, 'Videos'),
            NavItem(Icons.science_outlined, 'Lab'),
            NavItem(Icons.bar_chart_rounded, 'Progress'),
            NavItem(Icons.person_rounded, 'Profile'),
          ];
    final tab = app.homeTab.clamp(0, pages.length - 1);
    final stack = Column(
      children: [
        if (app.loginEnded)
          TopNotice(
            key: const Key('loginAgain'),
            text:
                'Your Google login has ended. New changes stay only on this '
                'phone.',
            action: 'Log in again',
            onTap: _busy ? null : () => _loginAgain(app),
          )
        else if (app.updateReady)
          TopNotice(
            key: const Key('updateApp'),
            text: 'A new version of the app is ready.',
            action: 'Update',
            onTap: () => openPlayStore(context),
            onClose: app.updateLater,
          ),
        Expanded(
          child: IndexedStack(index: tab, children: pages),
        ),
      ],
    );
    if (isWide(context)) {
      return Scaffold(
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkSideNav(items: items, index: tab, onTap: app.showTab),
            Expanded(
              child: SafeArea(child: MaxWidth(child: stack)),
            ),
          ],
        ),
      );
    }
    return Scaffold(
      extendBody: true,
      body: SafeArea(bottom: false, child: stack),
      bottomNavigationBar: InkNavBar(
        items: items,
        index: tab,
        onTap: app.showTab,
      ),
    );
  }
}

enum _Filter { mine, all, engineering, nonEngineering, oneYear, twoYears }

class TradesTab extends StatefulWidget {
  const TradesTab({super.key});

  @override
  State<TradesTab> createState() => _TradesTabState();
}

class _TradesTabState extends State<TradesTab> {
  String _q = '';
  _Filter? _f;
  List<String> _mine = const [];

  bool _keep(Trade t) {
    final q = _q.trim().toLowerCase();
    if (q.isNotEmpty &&
        !t.name.toLowerCase().contains(q) &&
        !t.nameMr.contains(q)) {
      return false;
    }
    return switch (_f!) {
      _Filter.mine => _mine.contains(t.id),
      _Filter.all => true,
      _Filter.engineering => t.group == TradeGroup.engineering,
      _Filter.nonEngineering => t.group != TradeGroup.engineering,
      _Filter.oneYear => t.years == 1,
      _Filter.twoYears => t.years == 2,
    };
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    _mine = app.profile?.trades ?? const [];
    if (_mine.isEmpty && _f == _Filter.mine) _f = _Filter.all;
    _f ??= _mine.isEmpty ? _Filter.all : _Filter.mine;
    final shown = trades.where(_keep).toList();
    const labels = {
      _Filter.mine: 'My trades',
      _Filter.all: 'All',
      _Filter.engineering: 'Engineering',
      _Filter.nonEngineering: 'Non-engg',
      _Filter.oneYear: '1 year',
      _Filter.twoYears: '2 years',
    };
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: TabHeader(
            kicker: 'Namaste, ${app.user?.firstName ?? ''} 👋',
            title: 'Pick your trade',
            trailing: const AccountMenu(),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              key: const Key('search'),
              onChanged: (v) => setState(() => _q = v),
              decoration: InputDecoration(
                hintText: tr(context, 'Search trades, e.g. Fitter, फिटर'),
                prefixIcon: Icon(Icons.search, color: K.ink),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
              children: [
                for (final f in _Filter.values)
                  if (f != _Filter.mine || _mine.isNotEmpty) ...[
                    InkChip(
                      labels[f]!,
                      on: _f == f,
                      onTap: () => setState(() => _f = f),
                    ),
                    const SizedBox(width: 8),
                  ],
              ],
            ),
          ),
        ),
        if (shown.isEmpty)
          const SliverToBoxAdapter(
            child: EmptyState(
              art: 'blueprint',
              title: 'No trade found',
              text: 'Try another name. More trades are added every month.',
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 120),
          sliver: SliverGrid.extent(
            maxCrossAxisExtent: 240,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: 0.92,
            children: [
              for (final t in shown)
                _TradeCard(
                  trade: t,
                  owned: [for (var y = 1; y <= t.years; y++) y]
                      .any((y) => app.entitlements.openCount(t.id, y) > 0),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => TradeScreen(trade: t)),
                  ),
                ),
            ],
          ),
        ),
      ],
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
  Widget build(BuildContext context) => InkBox(
    key: Key('trade_${trade.id}'),
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: Color(trade.tint),
              border: const Border(bottom: BorderSide(color: K.ink, width: 2)),
            ),
            padding: const EdgeInsets.all(6),
            child: Stack(
              children: [
                Center(child: Art(trade.art)),
                if (owned)
                  const Positioned(
                    right: 0,
                    top: 0,
                    child: Sticker(
                      'Owned',
                      color: K.lime,
                      textColor: K.ink,
                      angle: 0.06,
                    ),
                  ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                trade.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: K.serifStyle(19),
              ),
              Text(
                '${trade.nameMr} · ${trade.yearsLabel}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: K.mrStyle(13.5),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Everything the instructor has unlocked, ready to open.
class LibraryTab extends StatefulWidget {
  const LibraryTab({super.key});

  @override
  State<LibraryTab> createState() => _LibraryTabState();
}

class _LibraryTabState extends State<LibraryTab> {
  int _filter = 0; // 0 all, 1 lessons, 2 plans, 3 papers & lab, 4 videos

  static const _filters = ['All', 'Lessons', 'Plans', 'Papers & lab', 'Videos'];

  bool _keep(ModuleKind m) => switch (_filter) {
    1 => m == ModuleKind.interactive,
    2 =>
      m == ModuleKind.lessonPlans ||
          m == ModuleKind.demoPlans ||
          m == ModuleKind.splitUp,
    3 => m == ModuleKind.mockPapers || m == ModuleKind.digitalLab,
    4 => m == ModuleKind.videos,
    _ => true,
  };

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final rows = <(Trade, ModuleKind, ContentItem)>[];
    final videos = <Trade, List<ContentItem>>{};
    final ownedTrades = <String>{};
    var plans = 0, papers = 0, lab = 0;
    for (final t in trades) {
      for (final m in ModuleKind.values) {
        final seen = <String>{};
        for (var y = 1; y <= t.years; y++) {
          if (!app.entitlements.canOpen(t.id, m, y)) continue;
          ownedTrades.add(t.id);
          for (final c in contentFor(t.id, m, y)) {
            if (!seen.add(c.asset)) continue;
            if (m == ModuleKind.videos) {
              (videos[t] ??= []).add(c);
              continue;
            }
            rows.add((t, m, c));
            switch (m) {
              case ModuleKind.lessonPlans || ModuleKind.demoPlans:
                plans += c.count;
              case ModuleKind.mockPapers:
                papers += c.count;
              case ModuleKind.digitalLab:
                lab += c.count;
              default:
            }
          }
        }
      }
    }
    final shown = rows.where((r) => _keep(r.$2)).toList();

    Widget row(
      ModuleKind m,
      String title,
      String sub,
      Widget page, {
      Key? key,
    }) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 6),
      child: InkBox(
        key: key,
        radius: 16,
        shadow: 0,
        padding: const EdgeInsets.all(10),
        onTap: () =>
            Navigator.of(context)
                .push(MaterialPageRoute<void>(builder: (_) => page)),
        child: Row(
          children: [
            ModuleIcon(
              m == ModuleKind.videos ? Icons.folder : moduleIcon(m),
              color: moduleColor(m),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: K.mr,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      height: 1.15,
                    ),
                  ),
                  Text(
                    sub,
                    style: const TextStyle(
                      color: K.muted,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: K.ink),
          ],
        ),
      ),
    );

    Widget stat(String n, String label, Color c) => Expanded(
      child: InkBox(
        color: c,
        radius: 18,
        shadow: 3,
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          children: [
            Text(n, style: K.serifStyle(24)),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );

    return ListView(
      padding: const EdgeInsets.only(bottom: 120),
      children: [
        const TabHeader(kicker: 'माझे साहित्य', title: 'My library'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              stat('${ownedTrades.length}', 'Trades', K.sun),
              const SizedBox(width: 8),
              stat('$plans', 'Plans', K.pink),
              const SizedBox(width: 8),
              stat('$papers', 'Papers', K.mint),
              const SizedBox(width: 8),
              stat('$lab', 'Lab jobs', K.lilac),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              for (var i = 0; i < _filters.length; i++) ...[
                InkChip(
                  _filters[i],
                  on: _filter == i,
                  onTap: () => setState(() => _filter = i),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (_filter == 0 || _filter == 4) const _VideosSection(),
        if (rows.isEmpty && videos.isEmpty && _filter != 4)
          const EmptyState(
            art: 'emp',
            title: 'Nothing unlocked yet',
            text:
                'Open a trade from the Trades tab and buy the Jumbo pack '
                'or a single module. It will appear here.',
          ),
        // One folder per trade; its module folders and videos are inside.
        if (_keep(ModuleKind.videos))
          for (final MapEntry(key: t, value: v) in videos.entries)
            row(
              ModuleKind.videos,
              '${t.name} videos',
              '${v.length} ${v.length == 1 ? 'video' : 'videos'} in '
                  'module folders',
              FolderScreen(
                title: '${t.name} videos',
                module: ModuleKind.videos,
                items: v,
              ),
              key: Key('libraryVideos_${t.id}'),
            ),
        for (final (t, m, c) in shown)
          row(m, c.title, '${t.name} · ${m.title}', ContentScreen(item: c)),
      ],
    );
  }
}

/// The instructor's saved YouTube videos, to play in class.
class _VideosSection extends StatelessWidget {
  const _VideosSection();

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(child: Text('MY VIDEOS', style: K.label)),
              InkChip(
                '+ Add video',
                key: const Key('addVideo'),
                color: K.sun,
                onTap: () => showAddVideo(context),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (app.videos.isEmpty)
            const Text(
              'Save YouTube videos here to show them full screen in class.',
              style: TextStyle(color: K.muted, fontSize: 13),
            ),
          for (final v in app.videos)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkBox(
                radius: 16,
                shadow: 0,
                padding: const EdgeInsets.all(10),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => VideoScreen(video: v)),
                ),
                child: Row(
                  children: [
                    const ModuleIcon(Icons.play_arrow_rounded, color: K.pink),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        v.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: tr(context, 'Remove'),
                      icon: const Icon(Icons.delete_outline, color: K.muted),
                      onPressed: () => app.removeVideo(v),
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
