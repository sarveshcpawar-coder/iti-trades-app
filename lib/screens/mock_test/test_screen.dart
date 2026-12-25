import 'dart:async';

import 'package:material_ui/material_ui.dart' hide Text;

import '../../l10n/tr.dart';
import '../../models/catalog.dart';
import '../../models/mock_test.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import '../../widgets/layout.dart';
import 'parts.dart';
import 'result_screen.dart';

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
  TestScreen({super.key, required this.test, required List<Question> questions})
    : attempt = Attempt(test, questions);

  /// Goes on with a test that was left in the middle.
  TestScreen.resume(this.attempt, {super.key}) : test = attempt.test;

  final MockTest test;
  final Attempt attempt;

  @override
  State<TestScreen> createState() => _TestScreenState();
}

class _TestScreenState extends State<TestScreen> {
  late final Attempt _a = widget.attempt;
  late final AppState _app = AppScope.read(context);
  late final AppLifecycleListener _life;
  final _scaffold = GlobalKey<ScaffoldState>();
  Timer? _timer;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    // Keeps the time used as well when the app is put away.
    _life = AppLifecycleListener(onInactive: _keep);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      // The clock stops while an explanation is open.
      if (_a.checked[_a.current]) return;
      setState(() => _a.secondsUsed++);
      if (_a.secondsLeft <= 0) _submit(timeUp: true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _life.dispose();
    _strip.dispose();
    super.dispose();
  }

  void _keep() {
    if (!_done) _app.keepTest(_a);
  }

  /// Changes the attempt and saves it, in case the app closes.
  void _change(VoidCallback f) {
    setState(f);
    _keep();
  }

  Question get _q => _a.questions[_a.current];
  bool get _last => _a.current == _a.questions.length - 1;

  bool get _pyq => widget.test.kind == TestKind.pyq;
  final _strip = ScrollController();

  void _go(int i) {
    _change(() => _a.go(i));
    if (_strip.hasClients) {
      _strip.animateTo(
        (i * 44.0 - 130).clamp(0, _strip.position.maxScrollExtent),
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  void _saveNext() {
    _change(() => _a.marked[_a.current] = false);
    if (_last) {
      _openPalette();
    } else {
      _go(_a.current + 1);
    }
  }

  void _markNext() {
    _change(() => _a.marked[_a.current] = true);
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
    _app.finishTest(r);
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
          content: Text(
            _a.answered == 0
                ? 'You have not answered any question yet.'
                : 'Your answers are kept. You can continue this test later.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Stay'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Leave'),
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
          _keep();
          Navigator.of(context).pop();
          _app.refresh();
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
                        tooltip: tr(context, 'Leave test'),
                        onTap: () => Navigator.of(context).maybePop(),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.test.full
                                  ? '${trade?.name ?? ''} · ${widget.test.year == 1 ? '1st' : '2nd'} year'
                                  : widget.test.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                widget.test.full
                                    ? widget.test.title
                                    : widget.test.kind.title,
                                style: K.serifStyle(22, color: Colors.white),
                              ),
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
                          tooltip: tr(context, 'All questions'),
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
                if (_pyq && !wide) _numberStrip(),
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
    final mr = _a.lang != QLang.english;
    final en = _a.lang != QLang.marathi || q.qMr.isEmpty;
    return ListView(
      key: ValueKey(_a.current),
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
                  if (_pyq)
                    IconButton(
                      key: const Key('flag'),
                      tooltip: tr(context, 'Flag question'),
                      color: _a.marked[_a.current] ? K.sun : Colors.white,
                      icon: Icon(
                        _a.marked[_a.current]
                            ? Icons.flag
                            : Icons.outlined_flag,
                      ),
                      onPressed: () => _change(
                        () => _a.marked[_a.current] = !_a.marked[_a.current],
                      ),
                    ),
                  _LangSwitch(
                    value: _a.lang,
                    onChanged: (l) => setState(() => _a.lang = l),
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
                        QuestionText(q, mr: mr, en: en),
                        const SizedBox(height: 14),
                        if (_a.checked[_a.current]) ...[
                          ...markedOptions(q, _a.chosen[_a.current]),
                          if (hasExplanation(q)) ExplanationBox(q),
                        ] else
                          for (var i = 0; i < q.options.length; i++)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 9),
                              child: OptionTile(
                                key: Key('option$i'),
                                letter: String.fromCharCode(65 + i),
                                text:
                                    _a.lang == QLang.marathi &&
                                        q.optionMr(i).isNotEmpty
                                    ? q.optionMr(i)
                                    : q.options[i],
                                textMr: _a.lang == QLang.both
                                    ? q.optionMr(i)
                                    : '',
                                image: q.optionImage(i),
                                look: _a.chosen[_a.current] == i
                                    ? OptionLook.picked
                                    : OptionLook.plain,
                                onTap: () =>
                                    _change(() => _a.chosen[_a.current] = i),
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
                        if (askedIn(q).isEmpty)
                          'Q${_a.current + 1}'
                        else
                          askedIn(q),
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

  Widget _numberStrip() => SizedBox(
    height: 50,
    child: ListView.builder(
      controller: _strip,
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
      itemCount: _a.questions.length,
      itemBuilder: (_, i) => Padding(
        padding: const EdgeInsets.only(right: 6),
        child: SizedBox(
          width: 38,
          child: _PaletteCell(
            key: Key('num$i'),
            n: i + 1,
            state: _a.state(i),
            current: i == _a.current,
            onTap: () => _go(i),
          ),
        ),
      ),
    ),
  );

  Widget _pyqActions() {
    final checked = _a.checked[_a.current];
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      color: K.ink,
      child: MaxWidth(
        width: 900,
        child: Row(
          children: [
            _SmallAction(
              'Previous',
              key: const Key('prev'),
              onTap: _a.current == 0 ? null : () => _go(_a.current - 1),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: checked
                  ? _SmallAction(
                      _last ? 'Finish' : 'Next question',
                      key: const Key('next'),
                      color: K.saffron,
                      onTap: _last ? _submit : () => _go(_a.current + 1),
                    )
                  : _SmallAction(
                      'Check answer',
                      key: const Key('check'),
                      color: K.lime,
                      onTap: _a.chosen[_a.current] == null
                          ? null
                          : () => _change(() => _a.checked[_a.current] = true),
                    ),
            ),
            const SizedBox(width: 8),
            if (checked)
              _SmallAction(
                'Submit',
                key: const Key('submitPyq'),
                color: K.lilac,
                onTap: _submit,
              )
            else
              _SmallAction(
                _last ? 'Submit' : 'Skip',
                key: const Key('skip'),
                color: K.lilac,
                onTap: _last ? _submit : () => _go(_a.current + 1),
              ),
          ],
        ),
      ),
    );
  }

  Widget _actions() {
    if (_pyq) return _pyqActions();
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
                  : () => _change(() => _a.chosen[_a.current] = null),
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
            textAlign: TextAlign.center,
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
