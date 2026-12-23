import 'package:material_ui/material_ui.dart';

import '../../models/account.dart';
import '../../models/content.dart';
import '../../models/labs.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import '../account/join_card.dart';
import '../mock_test/tests_screen.dart';
import 'trainee_common.dart';

/// Trainee home: continue the last video, and the four ways to practise.
class TraineeHomeTab extends StatelessWidget {
  const TraineeHomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final trade = traineeTrade(app);
    final videos = traineeVideos(app);
    final labs = labsFor(trade.id);
    final tasks = labs.fold(0, (n, l) => n + l.tasks.length);
    final done = labs.fold(0, (n, l) => n + app.labTasksDone(l));
    void openTests({bool reading = false}) => Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TestsScreen(tradeIds: [trade.id], reading: reading),
      ),
    );
    Widget row(
      IconData i,
      Color c,
      String title,
      String sub,
      VoidCallback onTap,
    ) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: LineCard(
        key: Key('tile-$title'),
        leading: ModuleIcon(i, color: c, size: 44),
        title: title,
        sub: sub,
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    );
    final teacher = app.myJoin?.status == JoinStatus.linked
        ? app.myJoin!.teacherName
        : '';
    return RefreshIndicator(
      onRefresh: app.refreshLinks,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 120),
        children: [
          TabHeader(
            kicker: 'Namaste, ${app.user?.firstName ?? ''}',
            title: trade.name,
            trailing: const AccountMenu(color: K.mint),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (videos.isNotEmpty) _ContinueCard(videos: videos),
                const SizedBox(height: 16),
                Text(
                  teacher.isEmpty ? 'My class' : 'My class · $teacher',
                  style: K.label,
                ),
                const SizedBox(height: 8),
                const JoinCard(),
                const SizedBox(height: 18),
                const Text('Practice', style: K.label),
                const SizedBox(height: 8),
                row(
                  Icons.quiz_outlined,
                  K.sky,
                  'Tests',
                  'Practice tests, full test, PYQ',
                  openTests,
                ),
                row(
                  Icons.menu_book_rounded,
                  K.lilac,
                  'Question bank',
                  'Read with answers',
                  () => openTests(reading: true),
                ),
                row(
                  Icons.science_outlined,
                  K.lime,
                  'Digital lab',
                  tasks == 0 ? 'Coming soon' : '$done of $tasks tasks done',
                  () => app.showTab(2),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The last video if it is not finished, else the next one not yet watched.
class _ContinueCard extends StatelessWidget {
  const _ContinueCard({required this.videos});
  final List<ContentItem> videos;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final inOrder = [for (final f in videoFolders(videos)) ...f.$2];
    final left = inOrder.where((v) => !app.isWatched(videoId(v))).toList();
    if (left.isEmpty) return const SizedBox.shrink();
    final last = left.where((v) => videoId(v) == app.lastVideo).firstOrNull;
    final v = last ?? left.first;
    return InkBox(
      key: const Key('continueVideo'),
      color: K.green,
      padding: const EdgeInsets.all(16),
      onTap: () => openVideo(context, v),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  last == null ? 'Watch next' : 'Continue watching',
                  style: const TextStyle(
                    color: K.sun,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  v.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: K.serifStyle(20, color: Colors.white),
                ),
                const SizedBox(height: 10),
                InkBar(
                  app.watchedPercent(videoId(v)),
                  color: K.sun,
                  outline: Colors.white,
                  track: Colors.transparent,
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          const PlayDot(),
        ],
      ),
    );
  }
}
