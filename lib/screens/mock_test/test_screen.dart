import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../models/catalog.dart';
import '../../models/mock_test.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import '../../widgets/layout.dart';
import 'result_screen.dart';

/// Which language the question shows in, as in the DGT CBT's language box.
enum QLang { both, marathi, english }

/// Palette colours for each question state.
Color stateColor(QState s) => switch (s) {
  QState.notVisited => K.paper,
  QState.notAnswered => K.pink,
  QState.answered => K.lime,
  QState.marked => K.lilac,
  QState.answeredMarked => K.lilac,
};

String stateLabel(QState s) => switch (s) {
  QState.notVisited => 'Not visited',
  QState.notAnswered => 'Not answered',
  QState.answered => 'Answered',
  QState.marked => 'Marked for review',
  QState.answeredMarked => 'Answered & marked',
};

/// The exam screen, laid out like the DGT CBT: timer, question with
/// options, Save & Next, Mark for Review & Next, Clear Response, and a
/// numbered question palette with a Submit button.
class TestScreen extends StatefulWidget {
  const TestScreen({super.key, required this.test, required this.questions});
  final MockTest test;
  final List<Question> questions;

  @override
  State<TestScreen> createState() => _TestScreenState();
}

class _TestScreenState extends State<TestScreen> {
  late final Attempt _a = Attempt(widget.test, widget.questions);
  final _scaffold = GlobalKey<ScaffoldState>();
  Timer? _timer;
  QLang _lang = QLang.both;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _a.secondsUsed++);
      if (_a.secondsLeft <= 0) _submit(timeUp: true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Question get _q => _a.questions[_a.current];
  bool get _last => _a.current == _a.questions.length - 1;

  void _go(int i) => setState(() => _a.go(i));

  void _saveNext() {
    setState(() => _a.marked[_a.current] = false);
    if (_last) {
      _openPalette();
    } else {
      _go(_a.current + 1);
    }
  }

  void _markNext() {
    setState(() => _a.marked[_a.current] = true);
    if (_last) {
      _openPalette();
    } else {
      _go(_a.current + 1);
    }
  }

  void _openPalette() {
    if (!isWide(context)) _scaffold.currentState?.openEndDrawer();
  }

  Future<void> _submit({bool timeUp = false}) async {
    if (_done) return;
    if (!timeUp) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          backgroundColor: K.paper,
          title: Text('Submit the test?', style: K.serifStyle(22)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _summaryRow(
                'Answered',
                _a.count(QState.answered) + _a.count(QState.answeredMarked),
                K.lime,
              ),
              _summaryRow('Not answered', _a.count(QState.notAnswered), K.pink),
              _summaryRow(
                'Marked for review',
                _a.count(QState.marked),
                K.lilac,
              ),
              _summaryRow('Not visited', _a.count(QState.notVisited), K.paper),
              const SizedBox(height: 8),
              Text(
                'Time left ${examClock(_a.secondsLeft)}. '
                'You cannot change answers after submitting.',
                style: const TextStyle(color: K.muted, fontSize: 13),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Back to test'),
            ),
            FilledButton(
              key: const Key('confirmSubmit'),
              style: FilledButton.styleFrom(backgroundColor: K.green),
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Submit'),
            ),
          ],
        ),
      );
      if (ok != true || !mounted) return;
    }
    _done = true;
    _timer?.cancel();
    final r = _a.finish();
    AppScope.of(context).saveScore(r.test.id, r.percent);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ResultScreen(result: r, timeUp: timeUp),
      ),
    );
  }

  Future<bool> _confirmLeave() async =>
      await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          backgroundColor: K.paper,
          title: Text('Leave the test?', style: K.serifStyle(22)),
          content: const Text('Your answers will not be saved.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Stay'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Leave', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final trade = trades.where((t) => t.id == widget.test.tradeId).firstOrNull;
    final low = _a.secondsLeft <= 60;
    final palette = _Palette(
      attempt: _a,
      onTap: (i) {
        _go(i);
        if (!wide) Navigator.of(context).maybePop();
      },
      onSubmit: _submit,
    );
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmLeave() && context.mounted) {
          _timer?.cancel();
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        key: _scaffold,
        backgroundColor: K.green,
        endDrawer: wide
            ? null
            : Drawer(
                backgroundColor: K.cream,
                child: SafeArea(child: palette),
              ),
        body: CustomPaint(
          painter: const GridPainter(),
          child: SafeArea(
            child: Column(
              children: [
                // Header: close, title, timer, palette.
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                  child: Row(
                    children: [
                      _GhostButton(
                        icon: Icons.close,
                        tooltip: 'Leave test',
                        onTap: () => Navigator.of(context).maybePop(),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              [
                                trade?.name ?? '',
                                widget.test.year == 1 ? '1st year' : '2nd year',
                                if (!widget.test.full) widget.test.title,
                              ].join(' · '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              widget.test.full
                                  ? 'Full-length test'
                                  : 'Mock test',
                              style: K.serifStyle(22, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        key: const Key('timer'),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: low ? K.pink : K.sun,
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(color: K.ink, width: 2),
                          boxShadow: const [
                            BoxShadow(color: K.ink, offset: Offset(2, 2)),
                          ],
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.timer_outlined, size: 18),
                            const SizedBox(width: 4),
                            Text(
                              examClock(_a.secondsLeft),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (!wide) ...[
                        const SizedBox(width: 8),
                        _GhostButton(
                          key: const Key('openPalette'),
                          icon: Icons.grid_view_rounded,
                          tooltip: 'All questions',
                          onTap: _openPalette,
                        ),
                      ],
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: (_a.current + 1) / _a.questions.length,
                      minHeight: 8,
                      color: K.lime,
                      backgroundColor: Colors.white24,
                    ),
                  ),
                ),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _questionPane()),
                      if (wide)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(0, 12, 16, 16),
                          child: SizedBox(
                            width: 320,
                            child: InkBox(color: K.cream, child: palette),
                          ),
                        ),
                    ],
                  ),
                ),
                _actions(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _questionPane() {
    final q = _q;
    final mr = _lang != QLang.english;
    final en = _lang != QLang.marathi || q.qMr.isEmpty;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      children: [
        MaxWidth(
          width: 760,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Question ${_a.current + 1} of ${_a.questions.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  _LangSwitch(
                    value: _lang,
                    onChanged: (l) => setState(() => _lang = l),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  InkBox(
                    color: K.cream,
                    radius: 26,
                    shadow: 6,
                    padding: const EdgeInsets.fromLTRB(18, 26, 18, 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (q.image.isNotEmpty) ...[
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: K.muted),
                            ),
                            child: Image.network(
                              q.image,
                              height: 180,
                              errorBuilder: (_, _, _) => const SizedBox(
                                height: 60,
                                child: Center(
                                  child: Text('Picture needs internet'),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                        ],
                        if (mr && q.qMr.isNotEmpty)
                          Text(
                            q.qMr,
                            style: K.mrStyle(
                              21,
                              color: K.ink,
                              weight: FontWeight.w800,
                            ),
                          ),
                        if (en)
                          Text(
                            q.q,
                            style: mr && q.qMr.isNotEmpty
                                ? const TextStyle(color: K.muted, fontSize: 15)
                                : const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                          ),
                        const SizedBox(height: 16),
                        for (var i = 0; i < q.options.length; i++)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _OptionTile(
                              key: Key('option$i'),
                              letter: String.fromCharCode(65 + i),
                              text:
                                  _lang == QLang.marathi &&
                                      q.optionMr(i).isNotEmpty
                                  ? q.optionMr(i)
                                  : q.options[i],
                              textMr: _lang == QLang.both ? q.optionMr(i) : '',
                              selected: _a.chosen[_a.current] == i,
                              onTap: () =>
                                  setState(() => _a.chosen[_a.current] = i),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 22,
                    top: -14,
                    child: Sticker(
                      [
                        'Q${_a.current + 1}',
                        if (q.source.isNotEmpty) q.source,
                      ].join(' · '),
                      color: K.pink,
                      textColor: K.ink,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _actions() {
    final first = _a.current == 0;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      color: K.ink,
      child: MaxWidth(
        width: 900,
        child: Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: WrapAlignment.spaceBetween,
          children: [
            _SmallAction(
              'Previous',
              key: const Key('prev'),
              onTap: first ? null : () => _go(_a.current - 1),
            ),
            _SmallAction(
              'Clear response',
              key: const Key('clear'),
              onTap: _a.chosen[_a.current] == null
                  ? null
                  : () => setState(() => _a.chosen[_a.current] = null),
            ),
            _SmallAction(
              'Mark for review & next',
              key: const Key('markNext'),
              color: K.lilac,
              onTap: _markNext,
            ),
            _SmallAction(
              _last ? 'Save & finish' : 'Save & next',
              key: const Key('saveNext'),
              color: K.saffron,
              textColor: Colors.white,
              onTap: _saveNext,
            ),
          ],
        ),
      ),
    );
  }
}

Widget _summaryRow(String label, int n, Color c) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 3),
  child: Row(
    children: [
      Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(
          color: c,
          shape: BoxShape.circle,
          border: Border.all(color: K.ink, width: 1.5),
        ),
      ),
      const SizedBox(width: 10),
      Expanded(child: Text(label)),
      Text('$n', style: const TextStyle(fontWeight: FontWeight.w800)),
    ],
  ),
);

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    super.key,
    required this.letter,
    required this.text,
    required this.textMr,
    required this.selected,
    required this.onTap,
  });
  final String letter, text, textMr;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkBox(
    color: selected ? K.lime : K.paper,
    radius: 20,
    shadow: selected ? 4 : 0,
    onTap: onTap,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    child: Row(
      children: [
        Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? K.ink : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: K.ink, width: 2),
          ),
          child: selected
              ? const Icon(Icons.check, color: K.lime, size: 20)
              : Text(
                  letter,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: text,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                if (textMr.isNotEmpty && textMr != text)
                  TextSpan(text: ' · $textMr', style: K.mrStyle(16)),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _SmallAction extends StatelessWidget {
  const _SmallAction(
    this.label, {
    super.key,
    required this.onTap,
    this.color = K.paper,
    this.textColor = K.ink,
  });
  final String label;
  final VoidCallback? onTap;
  final Color color, textColor;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: onTap == null ? 0.45 : 1,
    child: Material(
      color: color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Colors.white, width: 1.5),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Text(
            label,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
        ),
      ),
    ),
  );
}

class _GhostButton extends StatelessWidget {
  const _GhostButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: Icon(icon, color: Colors.white),
      ),
    ),
  );
}

class _LangSwitch extends StatelessWidget {
  const _LangSwitch({required this.value, required this.onChanged});
  final QLang value;
  final ValueChanged<QLang> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget seg(QLang l, String t) => GestureDetector(
      onTap: () => onChanged(l),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: value == l ? K.sun : Colors.transparent,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text(
          t,
          style: TextStyle(
            fontFamily: K.mr,
            fontWeight: FontWeight.w700,
            fontSize: 13,
            color: value == l ? K.ink : Colors.white,
          ),
        ),
      ),
    );
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: Colors.white54),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          seg(QLang.both, 'दोन्ही'),
          seg(QLang.marathi, 'मराठी'),
          seg(QLang.english, 'English'),
        ],
      ),
    );
  }
}

/// The numbered question palette with its legend and the Submit button.
class _Palette extends StatelessWidget {
  const _Palette({
    required this.attempt,
    required this.onTap,
    required this.onSubmit,
  });
  final Attempt attempt;
  final ValueChanged<int> onTap;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final a = attempt;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Question palette', style: K.serifStyle(20)),
          const SizedBox(height: 10),
          for (final s in QState.values)
            _summaryRow(stateLabel(s), a.count(s), stateColor(s)),
          const Divider(height: 24, color: K.ink),
          Expanded(
            child: GridView.extent(
              maxCrossAxisExtent: 52,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              children: [
                for (var i = 0; i < a.questions.length; i++)
                  _PaletteCell(
                    key: Key('cell$i'),
                    n: i + 1,
                    state: a.state(i),
                    current: i == a.current,
                    onTap: () => onTap(i),
                  ),
              ],
            ),
          ),
          InkButton(
            key: const Key('submit'),
            label: 'Submit test',
            color: K.green,
            onPressed: onSubmit,
          ),
        ],
      ),
    );
  }
}

class _PaletteCell extends StatelessWidget {
  const _PaletteCell({
    super.key,
    required this.n,
    required this.state,
    required this.current,
    required this.onTap,
  });
  final int n;
  final QState state;
  final bool current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: stateColor(state),
            shape: state == QState.marked || state == QState.answeredMarked
                ? BoxShape.circle
                : BoxShape.rectangle,
            borderRadius:
                state == QState.marked || state == QState.answeredMarked
                ? null
                : BorderRadius.circular(10),
            border: Border.all(color: K.ink, width: current ? 3.5 : 2),
          ),
          child: Text(
            '$n',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        if (state == QState.answeredMarked)
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: K.green2,
                shape: BoxShape.circle,
                border: Border.all(color: K.ink, width: 1.5),
              ),
              child: const Icon(Icons.check, size: 11, color: Colors.white),
            ),
          ),
      ],
    ),
  );
}
