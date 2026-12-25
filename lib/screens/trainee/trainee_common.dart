import 'package:material_ui/material_ui.dart' hide Text;

import '../../l10n/tr.dart';
import '../../models/catalog.dart';
import '../../models/content.dart';
import '../../models/videos.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../content_screen.dart' show byModuleNumber;
import '../video_screen.dart';

/// The trade a trainee studies. The older test sign-in has none, so it shows
/// the first trade.
Trade traineeTrade(AppState app) => trades.firstWhere(
  (t) => app.profile?.trades.contains(t.id) ?? false,
  orElse: () => trades.first,
);

int traineeYear(AppState app) =>
    traineeTrade(app).years == 1 ? 1 : app.courseYear;

/// "Fitter · 2nd year".
String traineeKicker(AppState app) =>
    '${traineeTrade(app).name} · ${traineeYear(app) == 1 ? '1st' : '2nd'} year';

String videoId(ContentItem c) => c.isBunny ? c.bunnyId : c.youtubeId;

List<ContentItem> traineeVideos(AppState app) =>
    contentFor(traineeTrade(app).id, ModuleKind.videos, traineeYear(app));

/// Videos by syllabus module, in module order.
List<(String, List<ContentItem>)> videoFolders(List<ContentItem> videos) {
  final m = <String, List<ContentItem>>{};
  for (final v in videos) {
    m.putIfAbsent(v.folder.isEmpty ? 'Other' : v.folder, () => []).add(v);
  }
  // In syllabus order when every video says which outcomes it covers
  // ("LO 1.5.21–24"); else as listed.
  String lo(ContentItem c) => c.subtitle.substring(3);
  for (final f in m.values) {
    if (f.every((c) => c.subtitle.startsWith('LO '))) {
      f.sort((a, b) => byModuleNumber(lo(a), lo(b)));
    }
  }
  final names = m.keys.toList()..sort(byModuleNumber);
  return [for (final n in names) (n, m[n]!)];
}

/// Opens a video, and shows its new progress on return.
Future<void> openVideo(BuildContext context, ContentItem c) async {
  final app = AppScope.of(context);
  await Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => VideoScreen(
        video: VideoLink(
          title: c.title,
          youtubeId: videoId(c),
          chapters: c.chapters,
          bunny: c.isBunny,
        ),
      ),
    ),
  );
  app.refresh();
}

/// The price of a trainee module, on a small tag.
class TraineePrice extends StatelessWidget {
  const TraineePrice({super.key});

  @override
  Widget build(BuildContext context) =>
      InkChip(rupees(AppScope.of(context).prices.traineeModule), color: K.lime);
}

/// Outlined progress bar, 0 to 100.
class InkBar extends StatelessWidget {
  const InkBar(
    this.percent, {
    super.key,
    this.color = K.green,
    this.outline = K.ink,
    this.track = K.paper,
  });
  final int percent;
  final Color color;
  final Color outline;
  final Color track;

  @override
  Widget build(BuildContext context) => Container(
    height: 11,
    decoration: BoxDecoration(
      color: track,
      borderRadius: BorderRadius.circular(9),
      border: Border.all(color: outline, width: 2),
    ),
    alignment: Alignment.centerLeft,
    child: FractionallySizedBox(
      widthFactor: percent.clamp(0, 100) / 100,
      heightFactor: 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(6),
        ),
      ),
    ),
  );
}

/// The yellow round play button of the design.
class PlayDot extends StatelessWidget {
  const PlayDot({super.key, this.size = 56});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: K.sun,
      shape: BoxShape.circle,
      border: Border.all(color: K.ink, width: 2),
    ),
    child: Icon(Icons.play_arrow_rounded, size: size * 0.62, color: K.ink),
  );
}

/// A card with an icon, two lines, and what to show on the right.
class LineCard extends StatelessWidget {
  const LineCard({
    super.key,
    required this.leading,
    required this.title,
    this.sub = '',
    this.subFont,
    this.percent,
    this.trailing,
    this.color = K.paper,
    this.onTap,
  });
  final Widget leading;
  final String title;
  final String sub;
  final String? subFont;
  final int? percent;
  final Widget? trailing;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkBox(
    radius: 18,
    shadow: 3,
    color: color,
    padding: const EdgeInsets.all(12),
    onTap: onTap,
    child: Row(
      children: [
        leading,
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  height: 1.2,
                ),
              ),
              if (sub.isNotEmpty)
                Text(
                  sub,
                  style: TextStyle(
                    color: K.muted,
                    fontSize: 13,
                    fontFamily: subFont,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              if (percent != null) ...[
                const SizedBox(height: 6),
                InkBar(percent!),
              ],
            ],
          ),
        ),
        const SizedBox(width: 8),
        trailing ?? const Icon(Icons.chevron_right, color: K.ink),
      ],
    ),
  );
}

/// 1st / 2nd year switch, shown only for two-year trades.
class YearSwitch extends StatelessWidget {
  const YearSwitch({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    if (traineeTrade(app).years == 1) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final y in const [1, 2])
          Padding(
            padding: const EdgeInsets.only(left: 6),
            child: InkChip(
              y == 1 ? '1st yr' : '2nd yr',
              key: Key('year_$y'),
              on: app.courseYear == y,
              onTap: () => app.setCourseYear(y),
            ),
          ),
      ],
    );
  }
}

/// Green tick for something finished.
class DoneTick extends StatelessWidget {
  const DoneTick({super.key});

  @override
  Widget build(BuildContext context) =>
      const ModuleIcon(Icons.check_rounded, color: K.lime, size: 28);
}

/// Cards in one column on a phone, two on a laptop.
class CardColumns extends StatelessWidget {
  const CardColumns({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      const gap = 12.0;
      final cols = c.maxWidth >= 720 ? 2 : 1;
      final w = (c.maxWidth - gap * (cols - 1)) / cols;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [for (final k in children) SizedBox(width: w, child: k)],
      );
    },
  );
}
