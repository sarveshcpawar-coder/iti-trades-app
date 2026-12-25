import 'package:material_ui/material_ui.dart' hide Text;

import '../../l10n/tr.dart';
import '../../models/account.dart';
import '../../models/register.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../../widgets/class_widgets.dart';
import '../../widgets/layout.dart';
import '../../widgets/register_paper.dart';
import '../register/day_settings.dart';
import '../register/diary_screen.dart';

/// Trainee home card: enter the class code, wait for the instructor, then
/// open your own attendance and diary.
class JoinCard extends StatefulWidget {
  const JoinCard({super.key});

  @override
  State<JoinCard> createState() => _JoinCardState();
}

class _JoinCardState extends State<JoinCard> {
  final _code = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => _busy = true);
    final problem = await AppScope.of(context).requestJoin(_code.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = problem;
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final r = app.myJoin;
    final batch = app.myBatch;

    if (r != null && r.status == JoinStatus.linked && batch != null) {
      final t = r.traineeId;
      final all = batch.tally(t, batch.start, dateOnly(DateTime.now()));
      final short = batch.isShort(t);
      void open(Widget w) =>
          Navigator.of(context)
              .push(MaterialPageRoute<void>(builder: (_) => w));
      return Row(
        children: [
          Expanded(
            child: _Tile(
              key: const Key('myAttendance'),
              color: short ? K.pink : K.mint,
              top: Text(pct(all.percent), style: K.serifStyle(28)),
              title: 'My attendance',
              sub: short ? 'Below 80%' : null,
              onTap: () => open(const MyAttendanceScreen()),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: _Tile(
              key: const Key('myDiaryTile'),
              color: K.lilac,
              top: const Icon(Icons.menu_book_rounded, size: 32),
              title: 'My daily diary',
              onTap: () => open(
                DiaryScreen(
                  batch: batch,
                  onlyTrainee: t,
                  teacher: r.teacherName,
                ),
              ),
            ),
          ),
        ],
      );
    }

    if (r != null && r.status == JoinStatus.linked) {
      // Linked, but nothing of the class could be fetched yet.
      return InkBox(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Expanded(
              child: Text(
                'Your class could not be opened. Check the internet.',
              ),
            ),
            IconButton(
              key: const Key('refreshJoin'),
              tooltip: tr(context, 'Try again'),
              icon: const Icon(Icons.refresh),
              onPressed: app.refreshLinks,
            ),
          ],
        ),
      );
    }

    if (r != null && r.status == JoinStatus.pending) {
      return InkBox(
        color: K.sun,
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.hourglass_top, size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Request sent', style: K.serifStyle(20)),
                  Text(
                    '${r.teacherName.isEmpty ? 'Your instructor' : r.teacherName} '
                    'will accept it. Then your attendance and diary show '
                    'here.',
                  ),
                  GestureDetector(
                    key: const Key('cancelJoin'),
                    onTap: () => leaveClass(context),
                    child: const Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: Text(
                        'Cancel request',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              key: const Key('refreshJoin'),
              tooltip: tr(context, 'Check again'),
              icon: const Icon(Icons.refresh),
              onPressed: app.refreshLinks,
            ),
          ],
        ),
      );
    }

    return InkBox(
      color: K.green,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const ModuleIcon(Icons.qr_code_2, color: K.sun, size: 48),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Join your class',
                      style: K.serifStyle(20, color: Colors.white),
                    ),
                    Text(
                      r?.status == JoinStatus.declined
                          ? 'Your last request was not accepted. Check the '
                                'code with your instructor.'
                          : 'Enter the class code from your instructor to see '
                                'your attendance and daily diary.',
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('joinCode'),
                  controller: _code,
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(
                    hintText: tr(context, 'Class code, e.g. K7Q4MA'),
                  ),
                  onSubmitted: (_) => _send(),
                ),
              ),
              const SizedBox(width: 10),
              InkChip(
                'Join',
                key: const Key('sendJoin'),
                color: K.sun,
                onTap: _busy ? null : _send,
              ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(
              _error!,
              style: const TextStyle(color: K.sun, fontWeight: FontWeight.w700),
            ),
          ],
        ],
      ),
    );
  }
}

/// Takes back the request or leaves the class, and says if it did not work.
Future<void> leaveClass(BuildContext context) async {
  final bar = ScaffoldMessenger.of(context);
  final problem = await AppScope.read(context).leaveClass();
  if (problem != null) bar.showSnackBar(SnackBar(content: Text(problem)));
}

class _Tile extends StatelessWidget {
  const _Tile({
    super.key,
    required this.color,
    required this.top,
    required this.title,
    this.sub,
    required this.onTap,
  });
  final Color color;
  final Widget top;
  final String title;
  final String? sub;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkBox(
    color: color,
    padding: const EdgeInsets.all(14),
    onTap: onTap,
    child: SizedBox(
      height: 84,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          top,
          const Spacer(),
          if (sub != null)
            Text(
              sub!,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
          ),
        ],
      ),
    ),
  );
}

/// The trainee's own attendance: a month as a calendar, and H1 / H2.
class MyAttendanceScreen extends StatefulWidget {
  const MyAttendanceScreen({super.key});

  @override
  State<MyAttendanceScreen> createState() => _MyAttendanceScreenState();
}

class _MyAttendanceScreenState extends State<MyAttendanceScreen> {
  final _today = dateOnly(DateTime.now());
  late DateTime _m = DateTime(_today.year, _today.month);
  late DateTime _day = _today;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final b = app.myBatch;
    final t = app.myJoin?.traineeId;
    if (b == null || t == null) {
      return const Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              ScreenTitle(kicker: '', title: 'My attendance'),
              Text('You are not in a class now.'),
            ],
          ),
        ),
      );
    }
    final month = b.monthTally(t, _m.year, _m.month);
    final first = DateTime(b.start.year, b.start.month);

    (Color, Color) look(DateTime d) => d.isBefore(b.start)
        ? (Colors.transparent, K.muted)
        : b.kindOf(d) != DayKind.working
        ? (R.offBg, K.muted)
        : switch (b.mark(d, t)) {
            'P' => (K.mint, K.ink),
            'A' => (K.pink, K.ink),
            _ => (K.paper, K.ink),
          };

    String about(DateTime d) {
      if (d.isBefore(b.start)) return 'Before the batch started';
      if (b.kindOf(d) != DayKind.working) return b.offLabel(d);
      final mark = switch (b.mark(d, t)) {
        'P' => 'Present',
        'A' => 'Absent',
        _ => d.isAfter(_today) ? 'Working day' : 'Not marked yet',
      };
      return switch (b.statusOf(d)) {
        InstructorStatus.od => '$mark · instructor on duty outside',
        final s when s.away => '$mark · instructor on leave',
        _ => mark,
      };
    }

    Widget stat(String n, String label, Color c) => Expanded(
      child: InkBox(
        color: c,
        shadow: 3,
        radius: 16,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(n, style: K.serifStyle(22)),
            Text(label, style: const TextStyle(fontSize: 13)),
          ],
        ),
      ),
    );

    // Sunday first, as on a wall calendar.
    final lead = _m.weekday % 7;
    final count = DateTime(_m.year, _m.month + 1, 0).day;
    Widget cell(int n) {
      if (n < 1 || n > count) return const SizedBox(height: 40);
      final d = DateTime(_m.year, _m.month, n);
      final (bg, fg) = look(d);
      return GestureDetector(
        key: Key('day_$n'),
        onTap: () => setState(() => _day = d),
        child: Container(
          height: 36,
          margin: const EdgeInsets.all(2),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(
              color: fg == K.muted ? R.rule : K.ink,
              width: d == _day ? 3 : 1.4,
            ),
          ),
          child: Text(
            '$n',
            style: TextStyle(color: fg, fontWeight: FontWeight.w700),
          ),
        ),
      );
    }

    Widget key(Color c, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 13,
          height: 13,
          decoration: BoxDecoration(
            color: c,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: K.ink, width: 1.4),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12.5)),
      ],
    );

    void go(int by) => setState(() {
      _m = DateTime(_m.year, _m.month + by);
      _day = _m == DateTime(_today.year, _today.month) ? _today : _m;
    });

    final halves = [
      for (final (label, x) in [
        ('Till today', b.tally(t, b.start, _today)),
        ('H1', b.halfTally(t, b.h1)),
        ('H2', b.halfTally(t, b.h2)),
      ])
        if (x != null) '$label ${pct(x.percent)}',
    ];
    return Scaffold(
      backgroundColor: K.cream,
      body: SafeArea(
        child: MaxWidth(
          width: 560,
          child: RefreshIndicator(
            onRefresh: app.refreshLinks,
            child: ListView(
              padding: const EdgeInsets.only(bottom: 30),
              children: [
                ScreenTitle(
                  kicker: [
                    b.name,
                    app.myJoin!.teacherName,
                  ].where((s) => s.isNotEmpty).join(' · '),
                  title: 'My attendance',
                  trailing: PopupMenuButton<void>(
                    key: const Key('classMenu'),
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        key: const Key('leaveClass'),
                        onTap: () => _leave(context),
                        child: const Text('Leave this class'),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          stat('${month.present}', 'Present', K.mint),
                          const SizedBox(width: 10),
                          stat('${month.absent}', 'Absent', K.pink),
                          const SizedBox(width: 10),
                          stat(pct(month.percent), 'This month', K.sun),
                        ],
                      ),
                      const SizedBox(height: 14),
                      InkBox(
                        padding: const EdgeInsets.fromLTRB(12, 6, 12, 14),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                IconButton(
                                  key: const Key('prevMonth'),
                                  tooltip: tr(context, 'Previous month'),
                                  onPressed: _m.isAfter(first)
                                      ? () => go(-1)
                                      : null,
                                  icon: const Icon(Icons.chevron_left),
                                ),
                                Expanded(
                                  child: Text(
                                    '${monthsEn[_m.month - 1]} ${_m.year}',
                                    textAlign: TextAlign.center,
                                    style: K.serifStyle(20),
                                  ),
                                ),
                                IconButton(
                                  key: const Key('nextMonth'),
                                  tooltip: tr(context, 'Next month'),
                                  onPressed: () => go(1),
                                  icon: const Icon(Icons.chevron_right),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                for (final w in 'SMTWTFS'.split(''))
                                  Expanded(
                                    child: Text(
                                      w,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: K.muted,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            for (var r = 0; r * 7 < lead + count; r++)
                              Row(
                                children: [
                                  for (var c = 0; c < 7; c++)
                                    Expanded(child: cell(r * 7 + c - lead + 1)),
                                ],
                              ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 16,
                              children: [
                                key(K.mint, 'Present'),
                                key(K.pink, 'Absent'),
                                key(R.offBg, 'Holiday'),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      InkBox(
                        shadow: 3,
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              '${wdEn3[_day.weekday - 1]} ${dmy(_day)}',
                              style: const TextStyle(
                                color: K.muted,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              about(_day),
                              key: const Key('aboutDay'),
                              style: K.mrStyle(
                                16,
                                color: K.ink,
                                weight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        '${halves.join(' · ')}\n80% is needed in H1 and in H2.\n'
                        'Only you and your instructor can see this.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: b.isShort(t) ? R.maroon : K.muted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _leave(BuildContext context) async {
    final nav = Navigator.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: K.cream,
        title: const Text('Leave this class?'),
        content: const Text(
          'You will not see your attendance and diary here. Your instructor '
          'keeps the register.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('confirmLeave'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Leave'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    await leaveClass(context);
    if (context.mounted && AppScope.read(context).myJoin == null) nav.pop();
  }
}
