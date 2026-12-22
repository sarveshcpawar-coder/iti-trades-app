import 'package:material_ui/material_ui.dart';

import '../../models/labs.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import '../../widgets/html_view.dart';
import '../../widgets/layout.dart';
import 'trainee_common.dart';

/// The labs of the trainee's trade, with every task and its stars.
class TraineeLabTab extends StatelessWidget {
  const TraineeLabTab({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final trade = traineeTrade(app);
    final mine = labsFor(trade.id);
    return ListView(
      padding: const EdgeInsets.only(bottom: 120),
      children: [
        TabHeader(
          kicker: trade.name,
          title: 'Digital lab',
          trailing: const InkChip('Free', color: K.lime),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (mine.isEmpty)
                EmptyState(
                  art: trade.art,
                  title: 'The ${trade.name} lab is coming',
                  text: 'You will do practical tasks here on screen.',
                ),
              for (final lab in mine) ...[
                _LabHeader(lab: lab),
                const SizedBox(height: 14),
                CardColumns(
                  children: [
                    for (final (i, t) in lab.tasks.indexed)
                      _TaskCard(lab: lab, task: t, number: i + 1),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _LabHeader extends StatelessWidget {
  const _LabHeader({required this.lab});
  final Lab lab;

  @override
  Widget build(BuildContext context) {
    final done = AppScope.of(context).labTasksDone(lab);
    return InkBox(
      color: const Color(0xFFE2F7EE),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Art(lab.art, height: 88),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(lab.title, style: K.serifStyle(21)),
                const SizedBox(height: 2),
                Text(
                  lab.about,
                  style: const TextStyle(color: K.muted, fontSize: 13),
                ),
                const SizedBox(height: 8),
                Text(
                  '$done of ${lab.tasks.length} tasks done',
                  key: const Key('labDone'),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                InkBar(done * 100 ~/ lab.tasks.length),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.lab,
    required this.task,
    required this.number,
  });
  final Lab lab;
  final LabTask task;
  final int number;

  @override
  Widget build(BuildContext context) {
    final best = AppScope.of(context).labScores[lab.scoreKey(task)];
    final passed = (best ?? 0) >= labPass;
    return LineCard(
      key: Key('lab_${task.key}'),
      leading: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: passed ? K.mint : K.sun,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: K.ink, width: 2),
        ),
        child: Text(
          '$number',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      title: task.title,
      sub: task.titleMr,
      subFont: K.mr,
      trailing: best == null
          ? null
          : passed
          ? Stars(labStars(best), size: 20)
          : InkChip('$best%', color: K.pink),
      onTap: () => openLabTask(context, lab, task),
    );
  }
}

void openLabTask(BuildContext context, Lab lab, LabTask task) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LabScreen(lab: lab, task: task),
      ),
    );

/// The lab page, opened on one task. Each Check saves the score and shows
/// the result.
class LabScreen extends StatefulWidget {
  const LabScreen({super.key, required this.lab, required this.task});
  final Lab lab;
  final LabTask task;

  /// Tests have no web view: they set this to false.
  static bool usePage = true;

  @override
  State<LabScreen> createState() => LabScreenState();
}

class LabScreenState extends State<LabScreen> {
  bool _showing = false;

  /// Takes the lab page's message after Check.
  Future<void> onLab(String message) async {
    final r = LabResult.parse(message);
    if (r == null || !mounted || _showing) return;
    // The trainee can open another task from the lab's own list.
    final i = widget.lab.tasks.indexWhere((t) => t.key == r.task);
    if (i < 0) return;
    _showing = true;
    AppScope.of(context)
        .saveLabScore(widget.lab.scoreKey(widget.lab.tasks[i]), r.score);
    final next = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => LabResultScreen(lab: widget.lab, index: i, result: r),
      ),
    );
    _showing = false;
    if (next != true || !mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) =>
            LabScreen(lab: widget.lab, task: widget.lab.tasks[i + 1]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: K.cream,
    body: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: Row(
              children: [
                SquareButton(
                  icon: Icons.arrow_back,
                  onTap: () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.task.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: K.serifStyle(20),
                      ),
                      const Text(
                        'Press Check when you finish',
                        style: TextStyle(color: K.muted, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(height: 2, color: K.ink),
          Expanded(
            child: LabScreen.usePage
                ? HtmlView(
                    asset: widget.lab.asset,
                    task: widget.task.key,
                    onLab: onLab,
                  )
                : const SizedBox.expand(),
          ),
        ],
      ),
    ),
  );
}

class Stars extends StatelessWidget {
  const Stars(this.count, {super.key, this.size = 24, this.empty = K.ink});
  final int count;
  final double size;
  final Color empty;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$count of 3 stars',
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          Icon(
            i < count ? Icons.star_rounded : Icons.star_outline_rounded,
            size: size,
            color: i < count ? K.saffron : empty,
          ),
      ],
    ),
  );
}

/// What the lab found, and what to do next. Pops true for "Next task".
class LabResultScreen extends StatelessWidget {
  const LabResultScreen({
    super.key,
    required this.lab,
    required this.index,
    required this.result,
  });
  final Lab lab;
  final int index;
  final LabResult result;

  @override
  Widget build(BuildContext context) {
    final r = result;
    final stars = labStars(r.score);
    final hasNext = index + 1 < lab.tasks.length;
    Widget line(IconData icon, Color color, String en, String mr) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ModuleIcon(icon, color: color, size: 28),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(en, style: const TextStyle(fontWeight: FontWeight.w700)),
                if (mr.isNotEmpty) Text(mr, style: K.mrStyle(13.5)),
              ],
            ),
          ),
        ],
      ),
    );
    return Scaffold(
      backgroundColor: K.cream,
      body: SafeArea(
        child: MaxWidth(
          width: 640,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
            children: [
              Row(
                children: [
                  SquareButton(
                    icon: Icons.arrow_back,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(lab.title, style: const TextStyle(color: K.muted)),
                        Text(
                          'Task ${index + 1} checked',
                          style: K.serifStyle(23),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              InkBox(
                color: r.passed ? K.green : K.sun,
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    Stars(
                      stars,
                      size: 52,
                      empty: r.passed ? Colors.white : K.ink,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      r.passed
                          ? 'Task passed!'
                          : r.score >= 70
                          ? 'Almost there'
                          : 'Not yet',
                      style: K.serifStyle(
                        31,
                        color: r.passed ? Colors.white : K.ink,
                      ),
                    ),
                    Text(
                      r.passed
                          ? 'कार्य पूर्ण झाले!'
                          : 'चुका दुरुस्त करा, पुन्हा तपासा',
                      style: K.mrStyle(
                        17,
                        color: r.passed ? Colors.white : K.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Score ${r.score} · $labPass needed to pass',
                      style: TextStyle(
                        color: r.passed ? Colors.white : K.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text('WHAT THE LAB CHECKED', style: K.label),
              const SizedBox(height: 8),
              InkBox(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                child: Column(
                  children: [
                    if (r.issues.isEmpty)
                      line(
                        Icons.check_rounded,
                        K.lime,
                        'Every end is connected. Materials and sizes match.',
                        'कोणतीही चूक नाही.',
                      ),
                    for (final i in r.issues)
                      switch (i.level) {
                        IssueLevel.mistake => line(
                          Icons.close_rounded,
                          K.pink,
                          i.text,
                          i.textMr,
                        ),
                        IssueLevel.warning => line(
                          Icons.priority_high_rounded,
                          K.sun,
                          i.text,
                          i.textMr,
                        ),
                        IssueLevel.tip => line(
                          Icons.lightbulb_outline_rounded,
                          K.sky,
                          i.text,
                          i.textMr,
                        ),
                      },
                  ],
                ),
              ),
              const SizedBox(height: 20),
              if (r.passed && hasNext) ...[
                InkButton(
                  key: const Key('nextTask'),
                  label: 'Next task',
                  icon: Icons.arrow_forward,
                  onPressed: () => Navigator.of(context).pop(true),
                ),
                const SizedBox(height: 12),
              ],
              InkButton(
                key: const Key('backToBoard'),
                label: !r.passed
                    ? 'Fix it'
                    : stars < 3
                    ? 'Try again for 3 stars'
                    : 'Back to the board',
                color: r.passed ? K.paper : K.saffron,
                textColor: r.passed ? K.ink : Colors.white,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
