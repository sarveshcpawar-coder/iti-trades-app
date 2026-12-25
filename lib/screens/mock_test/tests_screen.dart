import 'package:material_ui/material_ui.dart' hide Text;

import '../../l10n/tr.dart';
import '../../models/catalog.dart';
import '../../models/content.dart' show testInfo;
import '../../models/mock_test.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../../widgets/layout.dart';
import '../../widgets/message.dart';
import '../help_screens.dart' show LinkRow;
import 'parts.dart';
import 'result_screen.dart';
import 'test_screen.dart';

const _tints = [K.sky, K.lime, K.pink, K.lilac, K.mint, K.sun];

String yearLabel(int y) => y == 1 ? '1st year' : '2nd year';

/// Start of the tests: full tests, subject tests and old papers of a trade.
/// With [reading], the same modules open as a question bank to read, with
/// the answers shown.
class TestsScreen extends StatefulWidget {
  const TestsScreen({
    super.key,
    required this.tradeIds,
    this.reading = false,
    this.year,
  });
  final List<String> tradeIds;

  /// The course year to open in. Trainees start in the year they study.
  final int? year;
  final bool reading;

  @override
  State<TestsScreen> createState() => _TestsScreenState();
}

class _TestsScreenState extends State<TestsScreen> {
  late int? _year = widget.year;
  String? _trade;

  /// The trade being downloaded, and whether that failed.
  String? _getting;
  bool _failed = false;

  Future<void> _get(AppState app, String trade) async {
    _getting = trade;
    _failed = false;
    final ok = await app.loadBank(trade);
    if (mounted && _getting == trade) setState(() => _failed = !ok);
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final trainee = app.user?.role == Role.trainee;
    final shown = [
      for (final t in trades)
        if (widget.tradeIds.contains(t.id) &&
            (testInfo(t.id) != null ||
                (!widget.reading && sharedEmployability(1).isNotEmpty)))
          t,
    ];
    final title = widget.reading ? 'Question bank' : 'Tests';
    if (shown.isEmpty) {
      return TestsPage(
        title: title,
        children: const [
          Padding(
            padding: EdgeInsets.all(30),
            child: Text(
              'Questions for your trade are being added. Check again soon.',
              textAlign: TextAlign.center,
              style: TextStyle(color: K.muted),
            ),
          ),
        ],
      );
    }
    final trade = shown.firstWhere(
      (t) => t.id == _trade,
      orElse: () => shown.first,
    );
    if (!app.bankReady(trade.id)) {
      if (_getting != trade.id) _get(app, trade.id);
      return TestsPage(
        title: title,
        sub: '${trade.name} · ${trade.nameMr}',
        children: [
          DownloadMessage(
            what: 'questions',
            onRetry: _failed
                ? () => setState(() {
                    _get(app, trade.id);
                  })
                : null,
          ),
        ],
      );
    }
    // A trade without its own questions still has employability.
    final bank =
        questionBanks[trade.id] ??
        QuestionBank(tradeId: trade.id, questions: const []);
    var years = bank.years.isEmpty
        ? [for (var y = 1; y <= trade.years; y++) y]
        : (bank.years.toList()..sort());
    if (!trainee) {
      // An instructor sees the years they bought.
      final mine = years.where(
        (y) => app.entitlements.canOpen(trade.id, ModuleKind.mockPapers, y),
      );
      if (mine.isNotEmpty) years = mine.toList();
    }
    final want = trainee ? app.courseYear : _year;
    final year = years.contains(want) ? want! : years.first;

    Widget section(TestKind kind, Color color, String en, String mr) {
      final mods = bank.modules(kind, year);
      if (mods.isEmpty) return const SizedBox.shrink();
      final n = mods.fold(0, (a, m) => a + m.questions.length);
      final asked = {for (final q in bank.of(kind, year)) ...q.asked}.toList()
        ..sort();
      return _SectionCard(
        key: Key('section-${kind.name}'),
        color: color,
        title: widget.reading && kind == TestKind.nimi
            ? 'Trade theory'
            : 'Old exam papers',
        sticker: asked.join(' · '),
        en: en,
        mr: mr,
        stats: [('$n', 'questions'), ('${mods.length}', 'modules')],
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ModulesScreen(
              tradeId: trade.id,
              kind: kind,
              year: year,
              reading: widget.reading,
            ),
          ),
        ),
      );
    }

    return TestsPage(
      title: title,
      sub: '${trade.name} · ${trade.nameMr}',
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (shown.length > 1)
              for (final t in shown)
                InkChip(
                  t.name,
                  key: Key('trade-${t.id}'),
                  on: t.id == trade.id,
                  onTap: () => setState(() => _trade = t.id),
                ),
          ],
        ),
        if (years.length > 1) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              for (final y in years)
                InkChip(
                  yearLabel(y),
                  key: Key('year-$y'),
                  on: y == year,
                  onTap: () => trainee
                      ? app.setCourseYear(y)
                      : setState(() => _year = y),
                ),
            ],
          ),
        ],
        if (widget.reading) ...[
          section(
            TestKind.nimi,
            K.sky,
            'All trade theory questions with the right answer.',
            'सर्व प्रश्न, योग्य उत्तरासह.',
          ),
          section(
            TestKind.pyq,
            K.sun,
            'Previous year questions with answer and explanation.',
            'प्रत्येक प्रश्नाचे स्पष्टीकरण.',
          ),
        ] else
          ..._tests(app, bank, year),
      ],
    );
  }

  /// Full tests, subject tests and old papers, as short rows.
  List<Widget> _tests(AppState app, QuestionBank bank, int year) {
    void open(Widget page) =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => page));
    void openModule(TestModule m) => open(
      m.sets.length == 1
          ? StartTestScreen(test: m.sets.single)
          : SetsScreen(module: m),
    );
    ModulesScreen modules(TestKind kind) =>
        ModulesScreen(tradeId: bank.tradeId, kind: kind, year: year);

    String best(MockTest t) => switch (app.bestScores[t.id]) {
      final b? => 'Best $b%',
      _ => '',
    };

    Widget head(String text, [String more = '']) => Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Text.rich(
        TextSpan(
          text: tr(context, text),
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          children: [
            if (more.isNotEmpty)
              TextSpan(
                text: ' · ${tr(context, more)}',
                style: const TextStyle(
                  color: K.muted,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
      ),
    );

    final random = bank.fullTest(year);
    final fixed = bank.fullTests(year);
    final theory = bank.modules(TestKind.nimi, year);
    final old = bank.modules(TestKind.pyq, year);
    final asked = {
      for (final q in bank.of(TestKind.pyq, year)) ...q.asked,
    }.toList()..sort();
    final hours = (random?.minutes ?? 0) ~/ 60;
    final wrong = wrongTest(app.wrongQuestions, bank.tradeId, year);
    final past = [
      for (final j in app.pastTests)
        if (j['trade'] == bank.tradeId && j['y'] == year) j,
    ];
    return [
      for (final j in app.openTests)
        if (j['trade'] == bank.tradeId && j['y'] == year)
          if (Attempt.fromJson(j) case final a?)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: LinkRow(
                key: Key('continue-${a.test.id}'),
                icon: Icons.play_arrow_rounded,
                color: K.sun,
                title: 'Continue ${a.test.title}',
                line:
                    '${a.answered} of ${a.questions.length} answered · '
                    '${examClock(a.secondsLeft)} left',
                onTap: () => open(TestScreen.resume(a)),
              ),
            ),
      if (random != null) ...[
        head(
          'Full tests',
          '${random.length} questions, '
              '${hours == 1 ? '1 hour' : '$hours hours'}',
        ),
        if (fixed.isNotEmpty)
          Row(
            children: [
              for (final (i, t) in fixed.indexed) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(
                  child: InkBox(
                    key: Key('full-${i + 1}'),
                    color: app.bestScores[t.id] == null ? K.sky : K.lime,
                    radius: 18,
                    shadow: 3,
                    onTap: () => open(StartTestScreen(test: t)),
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Test ${i + 1}', style: K.serifStyle(18)),
                        const SizedBox(height: 10),
                        Text(switch (app.bestScores[t.id]) {
                          final b? => 'Best $b%',
                          _ => 'Start',
                        }, style: const TextStyle(fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        const SizedBox(height: 10),
        LinkRow(
          key: const Key('full-random'),
          icon: Icons.shuffle_rounded,
          color: K.lilac,
          title: 'Random test',
          line: 'New questions every time',
          trailing: best(random),
          onTap: () => open(StartTestScreen(test: random)),
        ),
      ],
      head('Subject tests'),
      if (theory.isNotEmpty)
        LinkRow(
          key: const Key('section-nimi'),
          icon: Icons.menu_book_rounded,
          color: K.mint,
          title: kSubjects['TT']!,
          line: 'Module by module',
          onTap: () => open(modules(TestKind.nimi)),
        ),
      for (final (s, icon, color) in const [
        ('WCS', Icons.calculate_outlined, K.sun),
        ('ED', Icons.architecture_rounded, K.pink),
        ('ES', Icons.groups_rounded, K.sky),
      ])
        if (bank.subject(s, year) case final m?)
          LinkRow(
            key: Key('subject-$s'),
            icon: icon,
            color: color,
            title: m.title,
            line: '${m.questions.length} questions',
            trailing: m.sets.length == 1 ? best(m.sets.single) : '',
            onTap: () => openModule(m),
          ),
      if (old.isNotEmpty) ...[
        head('Old exam papers'),
        LinkRow(
          key: const Key('section-pyq'),
          icon: Icons.history_edu_rounded,
          color: K.lilac,
          title: 'PYQ with explanation',
          line: asked.join(', '),
          onTap: () => open(modules(TestKind.pyq)),
        ),
      ],
      if (wrong != null || past.isNotEmpty) head('My practice'),
      if (wrong != null)
        LinkRow(
          key: const Key('wrongQuestions'),
          icon: Icons.replay_rounded,
          color: K.pink,
          title: wrong.title,
          line: wrong.length == 1
              ? '1 question to try again'
              : '${wrong.length} questions to try again',
          onTap: () => open(StartTestScreen(test: wrong)),
        ),
      if (past.isNotEmpty)
        LinkRow(
          key: const Key('pastResults'),
          icon: Icons.history_rounded,
          color: K.mint,
          title: 'Past results',
          line: 'See your marks and answers again',
          onTap: () =>
              open(PastResultsScreen(tradeId: bank.tradeId, year: year)),
        ),
    ];
  }
}

/// The last finished tests of a trade and year. Tap one to see its answers.
class PastResultsScreen extends StatelessWidget {
  const PastResultsScreen({
    super.key,
    required this.tradeId,
    required this.year,
  });
  final String tradeId;
  final int year;

  @override
  Widget build(BuildContext context) => TestsPage(
    title: 'Past results',
    sub: '${tradeById(tradeId).name} · ${yearLabel(year)}',
    children: [
      for (final (i, j) in AppScope.of(context).pastTests.indexed)
        if (j['trade'] == tradeId && j['y'] == year)
          LinkRow(
            key: Key('past-$i'),
            icon: Icons.assignment_turned_in_outlined,
            color: _tints[i % _tints.length],
            title: '${j['title']}',
            line: _day('${j['at']}'),
            trailing: '${j['r']} / ${(j['q'] as List).length}',
            onTap: () {
              final r = Result.fromJson(j);
              if (r == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'The questions of this test have changed, so its '
                      'answers cannot be shown.',
                    ),
                  ),
                );
                return;
              }
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ResultScreen(result: r),
                ),
              );
            },
          ),
    ],
  );

  static String _day(String iso) {
    final d = DateTime.tryParse(iso);
    if (d == null) return '';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)}/${d.year}, '
        '${two(d.hour)}:${two(d.minute)}';
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    super.key,
    required this.color,
    required this.title,
    required this.en,
    required this.mr,
    required this.stats,
    required this.onTap,
    this.sticker = '',
  });
  final Color color;
  final String title, en, mr, sticker;
  final List<(String, String)> stats;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24),
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        InkBox(
          color: color,
          radius: 24,
          onTap: onTap,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: K.serifStyle(24)),
              const SizedBox(height: 4),
              Text(en, style: const TextStyle(fontWeight: FontWeight.w600)),
              Text(
                mr,
                style: K.mrStyle(15, color: K.ink, weight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (final (i, (n, label)) in stats.indexed) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(
                      child: InkBox(
                        radius: 14,
                        shadow: 0,
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        child: Column(
                          children: [
                            Text(
                              n,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 19,
                              ),
                            ),
                            Text(label, style: const TextStyle(fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        if (sticker.isNotEmpty)
          Positioned(
            right: 14,
            top: -14,
            child: Sticker(sticker, color: K.pink, textColor: K.ink),
          ),
      ],
    ),
  );
}

/// The modules of trade theory or PYQ, with how many sets each has.
class ModulesScreen extends StatelessWidget {
  const ModulesScreen({
    super.key,
    required this.tradeId,
    required this.kind,
    required this.year,
    this.reading = false,
  });
  final String tradeId;
  final TestKind kind;
  final int year;
  final bool reading;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final mods = questionBanks[tradeId]?.modules(kind, year) ?? const [];
    final rows = <Widget>[];
    var sem = 0;
    for (final (i, m) in mods.indexed) {
      if (m.sem != sem) {
        sem = m.sem;
        rows.add(
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 8),
            child: Text('SEMESTER $sem', style: K.label),
          ),
        );
      }
      final done = m.sets.where((s) => app.bestScores[s.id] != null).length;
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _Row(
            key: Key('module-${i + 1}'),
            badge: m.code,
            badgeColor: _tints[i % _tints.length],
            title: m.title,
            line: [
              if (m.titleMr.isNotEmpty) m.titleMr,
              '${m.questions.length} questions',
            ].join(' · '),
            chip: reading
                ? 'Read'
                : m.sets.length == 1
                ? switch (app.bestScores[m.sets.single.id]) {
                    final b? => 'Best $b%',
                    _ => '1 set',
                  }
                : done > 0
                ? '$done/${m.sets.length} sets'
                : '${m.sets.length} sets',
            chipColor: !reading && done == m.sets.length ? K.lime : K.paper,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => reading
                    ? ReadModuleScreen(module: m)
                    : m.sets.length == 1
                    ? StartTestScreen(test: m.sets.single)
                    : SetsScreen(module: m),
              ),
            ),
          ),
        ),
      );
    }
    return TestsPage(
      title: kind == TestKind.pyq ? 'Old exam papers' : kind.title,
      sub: '${tradeById(tradeId).name} · ${yearLabel(year)}',
      children: rows,
    );
  }
}

/// The sets of a module with more than [kSetSize] questions.
class SetsScreen extends StatelessWidget {
  const SetsScreen({super.key, required this.module});
  final TestModule module;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final n = module.questions.length;
    final done = [
      for (final s in module.sets)
        if (app.bestScores[s.id] != null) s.length,
    ].fold(0, (a, b) => a + b);
    return TestsPage(
      title: module.title,
      sub: '${module.kind.title} · ${module.code}',
      children: [
        Text(
          [
            if (module.titleMr.isNotEmpty) module.titleMr,
            '$n questions in ${module.sets.length} sets',
          ].join(' · '),
          style: const TextStyle(color: K.muted, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        for (final s in module.sets)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _Row(
              key: Key('set-${s.set}'),
              badge: '${s.set}',
              badgeColor: app.bestScores[s.id] == null ? K.sky : K.lime,
              title: 'Set ${s.set}',
              line:
                  'Q ${s.from} to ${s.from + s.length - 1} · '
                  '${s.minutes} min',
              chip: switch (app.bestScores[s.id]) {
                final b? => 'Best $b%',
                _ => 'Start',
              },
              chipColor: app.bestScores[s.id] == null ? K.sun : K.lime,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => StartTestScreen(test: s)),
              ),
            ),
          ),
        const SizedBox(height: 8),
        InkBox(
          color: K.mint,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '$done of $n questions done',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: n == 0 ? 0 : done / n,
                  minHeight: 12,
                  color: K.green,
                  backgroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    super.key,
    required this.badge,
    required this.badgeColor,
    required this.title,
    required this.line,
    required this.chip,
    required this.chipColor,
    required this.onTap,
  });
  final String badge, title, line, chip;
  final Color badgeColor, chipColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkBox(
    radius: 18,
    shadow: 2,
    onTap: onTap,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    child: Row(
      children: [
        Container(
          width: 46,
          height: 40,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            color: badgeColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: K.ink, width: 2),
          ),
          child: FittedBox(
            child: Text(
              badge,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ),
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
                ),
              ),
              Text(line, style: const TextStyle(color: K.muted, fontSize: 13)),
            ],
          ),
        ),
        const SizedBox(width: 8),
        IgnorePointer(child: InkChip(chip, color: chipColor)),
      ],
    ),
  );
}

/// Question bank: every question of a module with its answer, to read.
class ReadModuleScreen extends StatelessWidget {
  const ReadModuleScreen({super.key, required this.module});
  final TestModule module;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: K.cream,
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 792),
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
            itemCount: module.questions.length + 1,
            itemBuilder: (context, i) => i == 0
                ? Padding(
                    padding: const EdgeInsets.only(bottom: 16),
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
                                '${module.questions.length} questions '
                                'with answers',
                                style: const TextStyle(color: K.muted),
                              ),
                              Text(module.title, style: K.serifStyle(22)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: ReviewCard(n: i, q: module.questions[i - 1]),
                  ),
          ),
        ),
      ),
    ),
  );
}

/// The instructions page shown before the test starts, as in the CBT.
class StartTestScreen extends StatelessWidget {
  const StartTestScreen({super.key, required this.test});
  final MockTest test;

  @override
  Widget build(BuildContext context) {
    final paper = paperFor(test);
    final left = AppScope.of(context).openTests
        .where((j) => j['t'] == test.id)
        .map(Attempt.fromJson)
        .nonNulls
        .firstOrNull;
    final pyq = test.kind == TestKind.pyq;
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
          Expanded(child: Text(stateLabel(s))),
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
                          '${pyq ? '• Pick an option and tap Check answer. The right '
                                    'answer and its explanation open. The clock '
                                    'stops while you read.\n'
                                    '• Flag a question to see it again.\n' : '• Save & next keeps your answer and goes on. '
                                    'Mark for review & next flags the question to '
                                    'see again.\n'}'
                          '• Tap a question number to jump to any question.\n'
                          '• ${switch (test.kind) {
                            TestKind.nimi || TestKind.subject || TestKind.practice => 'You see your score and the right answers after you submit.',
                            TestKind.pyq => 'You see your score after you submit.',
                            TestKind.full => 'You see your score, and the explanations where there are any, after you submit.',
                          }}',
                          style: const TextStyle(height: 1.5),
                        ),
                        if (!pyq) ...[
                          const SizedBox(height: 12),
                          Text('Question palette', style: K.serifStyle(16)),
                          for (final s in QState.values) legend(s),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (left != null) ...[
                    InkButton(
                      key: const Key('continueTest'),
                      label:
                          'Continue, ${left.answered} of '
                          '${left.questions.length} answered',
                      icon: Icons.play_arrow_rounded,
                      onPressed: () => Navigator.of(context).pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (_) => TestScreen.resume(left),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  InkButton(
                    key: const Key('startTest'),
                    label: left == null ? 'Start test' : 'Start again',
                    icon: left == null
                        ? Icons.play_arrow_rounded
                        : Icons.refresh,
                    color: left == null ? K.saffron : K.paper,
                    textColor: left == null ? Colors.white : K.ink,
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
