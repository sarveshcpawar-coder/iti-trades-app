import 'package:material_ui/material_ui.dart';

import '../../models/catalog.dart';
import '../../models/mock_test.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../../widgets/answer_paper.dart';
import '../../widgets/layout.dart';
import 'parts.dart';
import 'tests_screen.dart';

enum _Show { all, wrong, skipped }

/// The score, marks by subject, and buttons to see the answers, print the
/// answer paper or take the test again.
class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key, required this.result, this.timeUp = false});
  final Result result;
  final bool timeUp;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _printing = false;

  /// The next set of the same module, if there is one.
  late final MockTest? _next = widget.result.test.full
      ? null
      : questionBanks[widget.result.test.tradeId]
            ?.modules(widget.result.test.kind, widget.result.test.year)
            .expand((m) => m.sets)
            .skipWhile((t) => t.id != widget.result.test.id)
            .skip(1)
            .take(1)
            .where((t) => t.set > 1)
            .firstOrNull;

  Future<void> _print() async {
    final app = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final r = widget.result;
    final p = app.profile;
    setState(() => _printing = true);
    try {
      await printAnswerPaper(
        r,
        PaperDetails(
          course:
              '${tradeById(r.test.tradeId).name} · ${yearLabel(r.test.year)}',
          name: p?.fullName ?? app.user?.name ?? '',
          iti: p?.iti ?? '',
          instructor: await app.instructorName(),
        ),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not make the answer paper.')),
      );
    }
    if (mounted) setState(() => _printing = false);
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.result;
    final bySubject = r.bySubject();
    final subjects = bySubject.length > 1;
    final marks = subjects ? bySubject : r.byChapter();
    final pass = r.percent >= 40;
    Widget stat(String n, String label, Color c) => Expanded(
      child: InkBox(
        color: c,
        radius: 18,
        shadow: 3,
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          children: [
            Text(n, style: K.serifStyle(24)),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
    return Scaffold(
      backgroundColor: K.cream,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
          children: [
            MaxWidth(
              width: 760,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      SquareButton(
                        icon: Icons.close,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          r.test.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: K.serifStyle(20),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  InkBox(
                    color: K.green,
                    radius: 26,
                    shadow: 6,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        if (widget.timeUp)
                          const Padding(
                            padding: EdgeInsets.only(bottom: 8),
                            child: Sticker(
                              'Time up',
                              color: K.pink,
                              textColor: K.ink,
                            ),
                          ),
                        Text(
                          '${r.right} / ${r.questions.length}',
                          key: const Key('score'),
                          style: K.serifStyle(52, color: Colors.white),
                        ),
                        Text(
                          '${r.percent}% · ${pass ? 'Well done!' : 'Keep practising'}'
                          ' · time ${examClock(r.seconds)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      stat('${r.right}', 'Right', K.lime),
                      const SizedBox(width: 10),
                      stat('${r.wrong}', 'Wrong', K.pink),
                      const SizedBox(width: 10),
                      stat('${r.skipped}', 'Skipped', K.paper),
                    ],
                  ),
                  if (r.test.full) ...[
                    const SizedBox(height: 18),
                    Text(
                      subjects ? 'MARKS BY SUBJECT' : 'MARKS BY MODULE',
                      style: K.label,
                    ),
                    const SizedBox(height: 8),
                    for (final e in marks.entries)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: Text(
                                e.key,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 4,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(99),
                                child: LinearProgressIndicator(
                                  value: e.value.$1 / e.value.$2,
                                  minHeight: 12,
                                  color: K.green2,
                                  backgroundColor: K.pink.withValues(
                                    alpha: 0.5,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text('${e.value.$1}/${e.value.$2}'),
                          ],
                        ),
                      ),
                  ],
                  const SizedBox(height: 18),
                  InkButton(
                    key: const Key('seeAnswers'),
                    label: 'See answers',
                    icon: Icons.check_rounded,
                    color: K.sun,
                    textColor: K.ink,
                    onPressed: () => Navigator.of(
                      context,
                    ).push(MaterialPageRoute(builder: (_) => AnswersScreen(r))),
                  ),
                  const SizedBox(height: 12),
                  InkButton(
                    key: const Key('printPaper'),
                    label: _printing ? 'Please wait…' : 'Print answer paper',
                    icon: Icons.print_outlined,
                    color: K.paper,
                    textColor: K.ink,
                    onPressed: _printing ? null : _print,
                  ),
                  const SizedBox(height: 12),
                  if (_next case final next?) ...[
                    InkButton(
                      key: const Key('nextSet'),
                      label: 'Start Set ${next.set}',
                      onPressed: () => Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (_) => StartTestScreen(test: next),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  InkButton(
                    key: const Key('retake'),
                    label: 'Take the test again',
                    icon: Icons.refresh,
                    color: _next == null ? K.saffron : K.paper,
                    textColor: _next == null ? Colors.white : K.ink,
                    onPressed: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (_) => StartTestScreen(test: r.test),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A grid of right and wrong answers; tap a number to see that question.
/// Tests with explanations also list every question.
class AnswersScreen extends StatefulWidget {
  const AnswersScreen(this.result, {super.key});
  final Result result;

  @override
  State<AnswersScreen> createState() => _AnswersScreenState();
}

class _AnswersScreenState extends State<AnswersScreen> {
  _Show _show = _Show.all;

  Widget _card(int i) {
    final r = widget.result;
    return ReviewCard(
      n: i + 1,
      q: r.questions[i],
      chosen: r.chosen[i],
      status: r.chosen[i] == null
          ? 'Skipped'
          : r.isRight(i)
          ? 'Right'
          : 'Wrong',
      explain: r.test.kind != TestKind.nimi,
    );
  }

  void _open(int i) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: K.cream,
    constraints: const BoxConstraints(maxWidth: 760),
    builder: (c) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: _card(i),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final r = widget.result;
    final idx = [
      for (var i = 0; i < r.questions.length; i++)
        if (_show == _Show.all ||
            (_show == _Show.wrong && r.chosen[i] != null && !r.isRight(i)) ||
            (_show == _Show.skipped && r.chosen[i] == null))
          i,
    ];
    return TestsPage(
      title: 'Answers',
      sub: r.test.title,
      children: [
        const SizedBox(height: 16),
        InkBox(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tap a number to see the question and its answer',
                style: TextStyle(color: K.muted, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  for (var i = 0; i < r.questions.length; i++)
                    GestureDetector(
                      key: Key('cell$i'),
                      onTap: () => _open(i),
                      child: Container(
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: r.chosen[i] == null
                              ? K.paper
                              : r.isRight(i)
                              ? K.lime
                              : K.pink,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: K.ink, width: 2),
                        ),
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        if (r.test.kind != TestKind.nimi) ...[
          const SizedBox(height: 18),
          Row(
            children: [
              const Expanded(
                child: Text('ANSWERS & EXPLANATIONS', style: K.label),
              ),
              for (final s in _Show.values)
                Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: InkChip(
                    switch (s) {
                      _Show.all => 'All',
                      _Show.wrong => 'Wrong',
                      _Show.skipped => 'Skipped',
                    },
                    on: _show == s,
                    onTap: () => setState(() => _show = s),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (idx.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'Nothing here.',
                textAlign: TextAlign.center,
                style: TextStyle(color: K.muted),
              ),
            ),
          for (final i in idx)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _card(i),
            ),
        ],
      ],
    );
  }
}
