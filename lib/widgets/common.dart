import 'package:material_ui/material_ui.dart';

import '../models/catalog.dart';
import '../state/app_state.dart';
import '../theme.dart';

/// App bar for inner screens: navy, with a two-line title.
AppBar mainBar(BuildContext context, String title, {String? subtitle}) =>
    AppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title),
          if (subtitle != null)
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Colors.white.withValues(alpha: 0.75),
              ),
            ),
        ],
      ),
    );

/// Navy header for the home tabs: small logo, greeting, big title, and an
/// optional card that overlaps the bottom edge.
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.greeting,
    required this.title,
    this.child,
  });
  final String greeting;
  final String title;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final header = Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Brand.navySoft, Brand.navyDeep],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 14, 20, child == null ? 24 : 64),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  BrandLogo(size: 30),
                  SizedBox(width: 8),
                  Text(
                    Brand.name,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                greeting,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 15,
                ),
              ),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (child == null) return header;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(padding: const EdgeInsets.only(bottom: 48), child: header),
        Positioned(left: 16, right: 16, bottom: 0, child: child!),
      ],
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, this.sub, {super.key});
  final String title;
  final String sub;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
      ),
      Text(sub, style: const TextStyle(color: Brand.muted, fontSize: 13.5)),
    ],
  );
}

/// A row card for a module: coloured icon, title, subtitle, and a pill.
class ModuleCard extends StatelessWidget {
  const ModuleCard({
    super.key,
    required this.module,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.onTap,
    this.icon,
  });
  final ModuleKind module;
  final String title;
  final String subtitle;
  final Widget trailing;
  final VoidCallback? onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            IconTile(
              icon ?? moduleIcon(module),
              color: Brand.moduleColors[module.id] ?? Brand.navy,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.2,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Brand.muted,
                      fontSize: 13.5,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            trailing,
          ],
        ),
      ),
    ),
  );
}

IconData moduleIcon(ModuleKind m) => switch (m) {
  ModuleKind.interactive => Icons.cast_for_education,
  ModuleKind.documents => Icons.description,
  ModuleKind.mockPapers => Icons.assignment,
  ModuleKind.digitalLab => Icons.science,
};

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.text,
  });
  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(32),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconTile(icon, color: Brand.navySoft, size: 72),
        const SizedBox(height: 16),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Brand.muted),
        ),
      ],
    ),
  );
}

/// Profile tab, shared by instructors and trainees.
class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final u = app.user;
    final initials = (u?.name ?? '?')
        .split(' ')
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();
    Widget row(IconData i, String a, String b) => ListTile(
      leading: Icon(i, color: Brand.navy),
      title: Text(a, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(b),
    );
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        const HomeHeader(greeting: 'माझी माहिती', title: 'Profile'),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Card(
            child: Column(
              children: [
                const SizedBox(height: 16),
                CircleAvatar(
                  radius: 34,
                  backgroundColor: Brand.saffronSoft,
                  child: Text(
                    initials,
                    style: const TextStyle(
                      color: Brand.saffron,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  u?.name ?? '',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  u?.role == Role.trainee ? 'Trainee' : 'Instructor',
                  style: const TextStyle(color: Brand.muted),
                ),
                const Divider(height: 28),
                row(Icons.phone_android, 'Mobile', '+91 ${u?.phone ?? ''}'),
                row(
                  Icons.lock_outline,
                  'Payments',
                  'All purchases go through Google Play',
                ),
                row(
                  Icons.support_agent,
                  'Help',
                  'Support contact will be added before launch',
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              foregroundColor: Brand.navy,
              side: const BorderSide(color: Brand.line),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => app.signOut(),
            icon: const Icon(Icons.logout),
            label: const Text('Sign out'),
          ),
        ),
        const SizedBox(height: 24),
        const Center(
          child: Text(
            '${Brand.name} · test version',
            style: TextStyle(color: Brand.muted, fontSize: 12.5),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
