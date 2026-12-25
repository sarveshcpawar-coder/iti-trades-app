import 'package:material_ui/material_ui.dart' hide Text;

import '../l10n/tr.dart';
import '../models/catalog.dart';
import '../state/app_state.dart';
import '../screens/account/sign_up_screen.dart';
import '../screens/account/trade_picker.dart';
import '../screens/help_screens.dart';
import '../theme.dart';

IconData moduleIcon(ModuleKind m) => switch (m) {
  ModuleKind.interactive => Icons.cast_for_education,
  ModuleKind.lessonPlans => Icons.menu_book,
  ModuleKind.demoPlans => Icons.co_present,
  ModuleKind.splitUp => Icons.calendar_month,
  ModuleKind.mockPapers => Icons.assignment,
  ModuleKind.digitalLab => Icons.science,
  ModuleKind.videos => Icons.smart_display,
};

Color moduleColor(ModuleKind m) => K.moduleColors[m.id] ?? K.sun;

class NavItem {
  const NavItem(this.icon, this.label);
  final IconData icon;
  final String label;
}

/// The floating ink navigation bar with a sunny pill on the active tab.
class InkNavBar extends StatelessWidget {
  const InkNavBar({
    super.key,
    required this.items,
    required this.index,
    required this.onTap,
  });
  final List<NavItem> items;
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
      child: Container(
        height: 66,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: K.ink,
          borderRadius: BorderRadius.circular(26),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            // Five tabs sit closer together so they fit a small phone.
            for (var i = 0; i < items.length; i++)
              Flexible(
                flex: i == index ? 1 : 0,
                child: Semantics(
                  button: true,
                  selected: i == index,
                  label: items[i].label,
                  child: GestureDetector(
                    onTap: () => onTap(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      height: 48,
                      padding: EdgeInsets.symmetric(
                        horizontal: items.length > 4
                            ? (i == index ? 12 : 6)
                            : (i == index ? 16 : 12),
                      ),
                      decoration: BoxDecoration(
                        color: i == index ? K.sun : Colors.transparent,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            items[i].icon,
                            color: i == index ? K.ink : Colors.white,
                            size: 24,
                          ),
                          if (i == index) ...[
                            const SizedBox(width: 8),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  items[i].label,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                    color: K.ink,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// Page top for a tab: small greeting, big serif title, optional trailing.
class TabHeader extends StatelessWidget {
  const TabHeader({super.key, this.kicker, required this.title, this.trailing});
  final String? kicker;
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(22, 12, 22, 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (kicker != null)
                Text(
                  kicker!,
                  style: const TextStyle(
                    color: K.muted,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              Text(title, style: K.serifStyle(32)),
            ],
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

/// Round initials badge, as in the design's "SP".
class Avatar extends StatelessWidget {
  const Avatar(this.initials, {super.key, this.color = K.lilac});
  final String initials;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 46,
    height: 46,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: K.ink, width: 2),
      boxShadow: const [BoxShadow(color: K.ink, offset: Offset(2, 2))],
    ),
    child: Text(
      initials,
      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
    ),
  );
}

/// The initials at the top right. Tap for My profile and Log out.
class AccountMenu extends StatelessWidget {
  const AccountMenu({super.key, this.color = K.lilac});
  final Color color;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    PopupMenuItem<VoidCallback> item(
      String key,
      IconData icon,
      String label,
      VoidCallback action,
    ) => PopupMenuItem(
      key: Key(key),
      value: action,
      child: Row(
        children: [
          Icon(icon, color: K.ink, size: 22),
          const SizedBox(width: 12),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
    return PopupMenuButton<VoidCallback>(
      key: const Key('accountMenu'),
      tooltip: tr(context, 'My account'),
      position: PopupMenuPosition.under,
      offset: const Offset(0, 6),
      color: K.paper,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: K.ink, width: 2),
      ),
      onSelected: (action) => action(),
      itemBuilder: (_) => [
        item(
          'menuProfile',
          Icons.person_rounded,
          'My profile',
          app.showProfile,
        ),
        item('menuLogOut', Icons.logout, 'Log out', app.signOut),
      ],
      child: Avatar(app.user?.initials ?? '', color: color),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.art,
    required this.title,
    required this.text,
  });
  final String art;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(28),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Art(art, height: 120),
        const SizedBox(height: 12),
        Text(title, textAlign: TextAlign.center, style: K.serifStyle(22)),
        const SizedBox(height: 6),
        Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(color: K.muted),
        ),
      ],
    ),
  );
}

/// Profile tab, shared by instructors and trainees.
/// The daily attendance reminder: off, or the time it comes.
class _ReminderRow extends StatelessWidget {
  const _ReminderRow();

  Future<void> _pick(BuildContext context, AppState app) async {
    final at = app.remindAt ?? 10 * 60;
    final time = await showTimePicker(
      context: context,
      helpText: tr(context, 'Remind me at'),
      initialTime: TimeOfDay(hour: at ~/ 60, minute: at % 60),
    );
    if (time == null) return;
    final allowed = await app.reminders!.ask().catchError((_) => false);
    if (allowed) return app.setRemindAt(time.hour * 60 + time.minute);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Notifications are not allowed. Turn them on for Kaushalya in your '
          "phone's settings, then try again.",
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final at = app.remindAt;
    return LinkRow(
      key: const Key('reminder'),
      icon: Icons.notifications_active_outlined,
      color: K.sun,
      title: 'Attendance reminder',
      line: at == null
          ? 'Reminds you if a working day is not marked'
          : 'On working days, if it is not marked',
      trailing: at == null
          ? 'Off'
          : TimeOfDay(hour: at ~/ 60, minute: at % 60).format(context),
      onTap: () async {
        if (at == null) return _pick(context, app);
        final change = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: K.cream,
            title: const Text('Attendance reminder'),
            content: const Text(
              'Comes on working days when a class is not marked. It does not '
              'come on holidays or on your leave.',
            ),
            actions: [
              TextButton(
                key: const Key('reminderOff'),
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Turn off'),
              ),
              FilledButton(
                key: const Key('reminderTime'),
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Change time'),
              ),
            ],
          ),
        );
        if (change == false) await app.setRemindAt(null);
        if (change == true && context.mounted) await _pick(context, app);
      },
    );
  }
}

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final u = app.user;
    final p = app.profile;
    Widget row(IconData i, String a, String b) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          ModuleIcon(i, color: K.cream, size: 38),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(a, style: const TextStyle(fontWeight: FontWeight.w800)),
                Text(b, style: const TextStyle(color: K.muted, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
    return ListView(
      padding: const EdgeInsets.only(bottom: 110),
      children: [
        const TabHeader(kicker: 'माझी माहिती', title: 'Profile'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: InkBox(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Avatar(u?.initials ?? '?', color: K.sun),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(u?.name ?? '', style: K.serifStyle(22)),
                          Text(
                            u?.role == Role.trainee ? 'Trainee' : 'Instructor',
                            style: const TextStyle(color: K.muted),
                          ),
                        ],
                      ),
                    ),
                    if (p != null)
                      IconButton(
                        key: const Key('editProfile'),
                        tooltip: tr(context, 'Edit my details'),
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => SignUpScreen.edit(edit: p),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                if (p != null && p.nameMr.isNotEmpty)
                  row(Icons.translate, 'Name in Marathi', p.nameMr),
                row(Icons.phone_android, 'Mobile', '+91 ${u?.phone ?? ''}'),
                if (p != null) ...[
                  row(Icons.school_outlined, 'ITI', p.iti),
                  if (p.email.isNotEmpty)
                    row(Icons.mail_outline, 'Google account', p.email),
                  Row(
                    children: [
                      Expanded(
                        child: row(
                          Icons.handyman_outlined,
                          p.role == Role.trainee ? 'Trade' : 'My trades',
                          p.trades.isEmpty
                              ? 'Not chosen yet'
                              : [
                                  for (final t in trades)
                                    if (p.trades.contains(t.id)) t.name,
                                ].join(', '),
                        ),
                      ),
                      InkChip(
                        'Change',
                        key: const Key('changeTrades'),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const TradePickerScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (p.code.isNotEmpty)
                    row(
                      Icons.qr_code_2,
                      'Class code',
                      '${p.code} · trainees enter this to join your class',
                    ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              if (app.reminders != null && u?.role == Role.instructor)
                const _ReminderRow(),
              LinkRow(
                key: const Key('language'),
                icon: Icons.translate,
                color: K.mint,
                title: 'भाषा / Language',
                line: 'Menus and buttons',
                trailing: app.marathiMenus ? 'मराठी' : 'English',
                onTap: () => app.setMarathiMenus(!app.marathiMenus),
              ),
              LinkRow(
                key: const Key('help'),
                icon: Icons.help_outline,
                color: K.sky,
                title: 'Help',
                line: 'Report a problem or ask us',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const HelpScreen()),
                ),
              ),
              LinkRow(
                key: const Key('policies'),
                icon: Icons.description_outlined,
                color: K.lilac,
                title: 'Policies',
                line: 'Privacy and how the app works',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const PoliciesScreen(),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: InkButton(
            key: const Key('signOut'),
            label: 'Log out',
            icon: Icons.logout,
            color: K.paper,
            textColor: K.ink,
            onPressed: () => app.signOut(),
          ),
        ),
        const SizedBox(height: 6),
        Center(
          child: TextButton.icon(
            key: const Key('deleteAccount'),
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            label: const Text(
              'Delete my account',
              style: TextStyle(color: Colors.red),
            ),
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  backgroundColor: K.cream,
                  title: const Text('Delete your account?'),
                  content: const Text(
                    'This removes your profile, classes, attendance, '
                    'unlocked items and test scores, online and on this '
                    'phone. It cannot be undone.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      key: const Key('confirmDelete'),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      onPressed: () => Navigator.of(ctx).pop(true),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              );
              if (ok != true) return;
              final problem = await app.deleteAccount();
              if (problem != null && context.mounted) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(problem)));
              }
            },
          ),
        ),
        const SizedBox(height: 22),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 28),
          child: Text(
            K.notGovt,
            textAlign: TextAlign.center,
            style: TextStyle(color: K.muted, fontSize: 12.5),
          ),
        ),
        const SizedBox(height: 6),
        const Center(
          child: Text(
            '${K.name} ${K.version}',
            style: TextStyle(color: K.muted, fontSize: 12.5),
          ),
        ),
      ],
    );
  }
}

/// Faint blueprint grid, drawn over green headers.
class GridPainter extends CustomPainter {
  const GridPainter({this.step = 22});
  final double step;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = K.green2.withValues(alpha: 0.6)
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// A trade's illustration on its tint, in an ink-outlined tile.
class TradeTile extends StatelessWidget {
  const TradeTile(this.trade, {super.key, this.size = 120, this.angle = 0});
  final Trade trade;
  final double size;
  final double angle;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: angle,
    child: SizedBox(
      width: size,
      height: size,
      child: InkBox(
        color: Color(trade.tint),
        radius: size * 0.17,
        shadow: size > 100 ? 5 : 3,
        padding: EdgeInsets.all(size * 0.08),
        child: Center(child: Art(trade.art)),
      ),
    ),
  );
}

/// How a span of years reads for [trade]: "1 year", "1st year", "1st + 2nd year".
String scopeText(Trade trade, YearScope s) => switch (s) {
  YearScope.year1 => trade.years == 1 ? '1-year course' : '1st year',
  YearScope.year2 => '2nd year',
  YearScope.both => '1st + 2nd year',
};

String productTitle(Product p) {
  final t = tradeById(p.tradeId);
  return p.isJumbo ? '${t.name} · Jumbo' : '${t.name} · ${p.module!.title}';
}

String productSubtitle(Product p) {
  final t = tradeById(p.tradeId);
  return p.isJumbo
      ? 'All ${ModuleKind.values.length} modules · ${scopeText(t, p.scope)}'
      : '${p.module!.subtitle} · ${scopeText(t, p.scope)}';
}

String shortDate(DateTime d) {
  const m = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${d.day} ${m[d.month - 1]} ${d.year}';
}

/// Side menu used on laptops and tablets in landscape, in place of the
/// bottom bar.
class InkSideNav extends StatelessWidget {
  const InkSideNav({
    super.key,
    required this.items,
    required this.index,
    required this.onTap,
  });
  final List<NavItem> items;
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) => Container(
    width: 232,
    color: K.ink,
    padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
    child: SafeArea(
      right: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const KaushalyaLogo(size: 40),
              const SizedBox(width: 10),
              Text(K.name, style: K.serifStyle(22, color: Colors.white)),
            ],
          ),
          const SizedBox(height: 28),
          for (var i = 0; i < items.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Semantics(
                button: true,
                selected: i == index,
                label: items[i].label,
                child: GestureDetector(
                  onTap: () => onTap(i),
                  child: Container(
                    height: 50,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: i == index ? K.sun : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          items[i].icon,
                          color: i == index ? K.ink : Colors.white,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          items[i].label,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            color: i == index ? K.ink : Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          const Spacer(),
          const Text(
            K.notGovt,
            style: TextStyle(color: Colors.white54, fontSize: 11),
          ),
        ],
      ),
    ),
  );
}
