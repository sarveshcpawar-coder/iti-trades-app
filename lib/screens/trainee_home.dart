import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../widgets/common.dart';
import '../state/app_state.dart';

/// Trainee home. Question bank, mock tests and batch joining come next.
class TraineeHome extends StatefulWidget {
  const TraineeHome({super.key});

  @override
  State<TraineeHome> createState() => _TraineeHomeState();
}

class _TraineeHomeState extends State<TraineeHome> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: const [_PracticeTab(), ProfileTab()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.school_outlined),
            selectedIcon: Icon(Icons.school, color: Brand.saffron),
            label: 'Practice',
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

class _PracticeTab extends StatelessWidget {
  const _PracticeTab();

  @override
  Widget build(BuildContext context) {
    final first = (AppScope.of(context).user?.name ?? '').split(' ').first;
    Widget tile(IconData i, Color c, String title, String sub) => Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconTile(i, color: c),
            const Spacer(),
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            Text(sub, style: const TextStyle(color: Brand.muted, fontSize: 13)),
            const SizedBox(height: 6),
            const Pill('Soon', color: Brand.muted, bg: Color(0xFFEEF1F6)),
          ],
        ),
      ),
    );
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: HomeHeader(
            greeting: 'नमस्कार, $first',
            title: 'My practice',
            child: Container(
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
                  IconTile(Icons.qr_code_2, color: Brand.saffron, size: 52),
                  SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Join your class',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          'Enter the batch code from your instructor. Coming soon.',
                          style: TextStyle(color: Brand.muted, fontSize: 13.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          sliver: SliverGrid.extent(
            maxCrossAxisExtent: 220,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.85,
            children: [
              tile(
                Icons.quiz,
                const Color(0xFF1565C0),
                'Question bank',
                'Chapter-wise MCQs',
              ),
              tile(
                Icons.timer,
                const Color(0xFFE65100),
                'Mock tests',
                'Like the CBT exam',
              ),
              tile(
                Icons.science,
                const Color(0xFF00838F),
                'Lab tasks',
                'From your instructor',
              ),
              tile(
                Icons.insights,
                Brand.green,
                'My progress',
                'Scores, weak chapters',
              ),
            ],
          ),
        ),
      ],
    );
  }
}
