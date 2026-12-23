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
    final folders = videoFolders(videos).length;
    final tasks = labsFor(trade.id).fold(0, (n, l) => n + l.tasks.length);
    void openTests({bool reading = false}) => Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TestsScreen(tradeIds: [trade.id], reading: reading),
      ),
    );
    Widget tile(
      IconData i,
      Color c,
      String title,
      String sub,
      VoidCallback onTap,
    ) => InkBox(
      key: Key('tile-$title'),
      color: c,
      padding: const EdgeInsets.all(13),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ModuleIcon(i, color: K.paper, size: 42),
              const TraineePrice(),
            ],
          ),
          const Spacer(),
          Text(title, style: K.serifStyle(19)),
          const SizedBox(height: 2),
          Text(
            sub,
            maxLines: 2,
            style: const TextStyle(
              fontSize: 12.5,
              height: 1.2,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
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
            kicker: 'Namaste, ${app.user?.firstName ?? ''} · ${trade.name}',
            title: 'My practice',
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
                GridView(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 260,
                    mainAxisExtent: 146,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                  ),
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    tile(
                      Icons.play_arrow_rounded,
                      K.pink,
                      'Videos',
                      videos.isEmpty
                          ? 'Coming soon'
                          : '${_n(videos.length, 'video')} in '
                                '${_n(folders, 'folder')}',
                      () => app.showTab(1),
                    ),
                    tile(
                      Icons.science_outlined,
                      K.lime,
                      'Digital lab',
                      tasks == 0
                          ? 'Coming soon'
                          : '$tasks tasks to do on screen',
                      () => app.showTab(2),
                    ),
                    tile(
                      Icons.menu_book_rounded,
                      K.lilac,
                      'Question bank',
                      'Read with answers',
                      () => openTests(reading: true),
                    ),
                    tile(
                      Icons.quiz_outlined,
                      K.sky,
                      'Mock tests',
                      'NIMI, PYQ, full test',
                      openTests,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Each module is ${rupees(app.prices.traineeModule)}. '
                  'Free while the app is being tested.',
                  key: const Key('traineePriceNote'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: K.muted, fontSize: 13),
                ),
                const SizedBox(height: 16),
                LineCard(
                  key: const Key('openProgress'),
                  color: K.sun,
                  leading: const ModuleIcon(
                    Icons.bar_chart_rounded,
                    color: K.paper,
                    size: 44,
                  ),
                  title: 'My progress',
                  sub: 'Scores and weak chapters',
                  onTap: () => app.showTab(3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _n(int n, String what) => '$n $what${n == 1 ? '' : 's'}';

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
