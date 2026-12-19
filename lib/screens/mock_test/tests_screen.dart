import 'package:material_ui/material_ui.dart';

import '../../models/catalog.dart';
import '../../models/mock_test.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../../widgets/layout.dart';
import 'test_screen.dart';

/// Chapter-wise tests and the full-length test of each trade, from the
/// trade's question file.
class TestsScreen extends StatefulWidget {
  const TestsScreen({super.key, required this.tradeIds});
  final List<String> tradeIds;

  @override
  State<TestsScreen> createState() => _TestsScreenState();
}

class _TestsScreenState extends State<TestsScreen> {
  int _year = 1;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final shown = [
      for (final t in trades)
        if (widget.tradeIds.contains(t.id) && questionBanks[t.id] != null)
          (t, questionBanks[t.id]!),
    ];
    final years = {for (final s in shown) ...s.$2.years}.toList()..sort();
    if (years.isNotEmpty && !years.contains(_year)) _year = years.first;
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
                        icon: Icons.arrow_back,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text('Mock tests', style: K.serifStyle(26)),
                      ),
                      if (years.length > 1)
                        for (final y in years)
                          Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: InkChip(
                              y == 1 ? '1st yr' : '2nd yr',
                              on: _year == y,
                              onTap: () => setState(() => _year = y),
                            ),
                          ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Like the DGT CBT: timer, question palette, mark for '
                    'review. Answers and explanations after you submit.',
                    style: TextStyle(color: K.muted),
                  ),
                  if (shown.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(30),
                      child: Text(
                        'Questions for your trade are being added. '
                        'Check again soon.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: K.muted),
                      ),
                    ),
                  for (final (trade, bank) in shown) ...[
                    const SizedBox(height: 18),
                    Text(
                      '${trade.name.toUpperCase()} · ${trade.nameMr}',
                      style: K.label,
                    ),
                    const SizedBox(height: 10),
                    for (final t in bank.tests(_year))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _TestRow(test: t, best: app.bestScores[t.id]),
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TestRow extends StatelessWidget {
  const _TestRow({required this.test, this.best});
  final MockTest test;
  final int? best;

  @override
  Widget build(BuildContext context) {
    final bank = questionBanks[test.tradeId];
    final n = test.full && bank != null
        ? (test.questions.length < bank.fullQuestions
              ? test.questions.length
              : bank.fullQuestions)
        : test.questions.length;
    return InkBox(
      key: Key('test-${test.id}'),
      color: test.full ? K.sun : K.paper,
      radius: 20,
      shadow: test.full ? 4 : 2,
      padding: const EdgeInsets.all(14),
      onTap: () => Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => StartTestScreen(test: test))),
      child: Row(
        children: [
          ModuleIcon(
            test.full ? Icons.timer : Icons.quiz_outlined,
            color: test.full ? K.saffron : K.sky,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  test.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                Text(
                  '$n questions · ${test.minutes} min',
                  style: const TextStyle(color: K.muted, fontSize: 13),
                ),
              ],
            ),
          ),
          if (best != null)
            InkChip('Best $best%', color: best! >= 40 ? K.lime : K.pink),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}

/// The instructions page shown before the test starts, as in the CBT.
class StartTestScreen extends StatelessWidget {
  const StartTestScreen({super.key, required this.test});
  final MockTest test;

  @override
  Widget build(BuildContext context) {
    final bank = questionBanks[test.tradeId];
    final paper = bank == null ? test.questions : paperFor(test, bank);
    Widget legend(QState s) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: stateColor(s),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: K.ink, width: 2),
            ),
          ),
          const SizedBox(width: 10),
          Text(stateLabel(s)),
        ],
      ),
    );
    return Scaffold(
      backgroundColor: K.cream,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
          children: [
            MaxWidth(
              width: 640,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      SquareButton(
                        icon: Icons.arrow_back,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          test.title,
                          style: K.serifStyle(24),
                          maxLines: 2,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  InkBox(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Instructions', style: K.serifStyle(20)),
                        const SizedBox(height: 8),
                        Text(
                          '• ${paper.length} questions, '
                          '${test.minutes} minutes. The test submits itself '
                          'when the timer reaches 00:00.\n'
                          '• Each question has one right answer. No marks '
                          'are cut for a wrong answer.\n'
                          '• Save & next keeps your answer and goes on. '
                          'Mark for review & next flags the question to see '
                          'again.\n'
                          '• Tap a number in the question palette to jump to '
                          'any question.\n'
                          '• See every answer with its explanation after '
                          'you submit.',
                          style: const TextStyle(height: 1.5),
                        ),
                        const SizedBox(height: 12),
                        Text('Question palette', style: K.serifStyle(16)),
                        for (final s in QState.values) legend(s),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  InkButton(
                    key: const Key('startTest'),
                    label: 'Start test',
                    icon: Icons.play_arrow_rounded,
                    onPressed: paper.isEmpty
                        ? null
                        : () => Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (_) =>
                                  TestScreen(test: test, questions: paper),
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
