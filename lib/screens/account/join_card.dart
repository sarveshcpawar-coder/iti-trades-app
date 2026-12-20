import 'package:material_ui/material_ui.dart';

import '../../models/account.dart';
import '../../models/register.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../../widgets/layout.dart';
import '../../widgets/register_paper.dart';
import '../register/day_settings.dart';

/// Trainee home card: enter the class code, wait for the instructor, then
/// see your own attendance.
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
      final today = dateOnly(DateTime.now());
      final all = batch.tally(t, batch.start, today);
      final short = batch.isShort(t);
      return InkBox(
        key: const Key('myAttendance'),
        color: short ? const Color(0xFFFBE3E3) : K.mint,
        padding: const EdgeInsets.all(16),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => MyAttendanceScreen(batch: batch, traineeId: t),
          ),
        ),
        child: Row(
          children: [
            Text(pct(all.percent), style: K.serifStyle(34)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('My attendance', style: K.serifStyle(20)),
                  Text(
                    short
                        ? 'Below 80%. Attend every day to catch up.'
                        : '${all.present} present · ${all.absent} absent · ${batch.name}',
                    style: TextStyle(
                      color: short ? R.maroon : K.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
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
                    'Class ${r.code}. Your instructor will accept it, then '
                    'your attendance shows here.',
                  ),
                ],
              ),
            ),
            IconButton(
              key: const Key('refreshJoin'),
              tooltip: 'Check again',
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
                                'your attendance.',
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
                  decoration: const InputDecoration(
                    hintText: 'Class code, e.g. K7Q4MA',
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

/// The trainee's own attendance, month by month, with H1 / H2.
class MyAttendanceScreen extends StatelessWidget {
  const MyAttendanceScreen({
    super.key,
    required this.batch,
    required this.traineeId,
  });
  final Batch batch;
  final String traineeId;

  @override
  Widget build(BuildContext context) {
    final b = batch;
    final today = dateOnly(DateTime.now());
    final months = <DateTime>[];
    for (
      var m = DateTime(b.start.year, b.start.month);
      !m.isAfter(today);
      m = DateTime(m.year, m.month + 1)
    ) {
      months.add(m);
    }
    final all = b.tally(traineeId, b.start, today);
    Widget cell(String s, {bool bold = false, Color? color}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      child: Text(
        s,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
          color: color,
        ),
      ),
    );
    final rows = [
      for (final m in months.reversed)
        (
          '${monthsEn[m.month - 1]} ${m.year}',
          b.monthTally(traineeId, m.year, m.month),
          b.carriedTally(traineeId, m.year, m.month),
        ),
    ];
    return Scaffold(
      backgroundColor: R.paper,
      appBar: AppBar(
        backgroundColor: R.paper,
        title: Text('My attendance', style: K.serifStyle(22)),
      ),
      body: SafeArea(
        child: MaxWidth(
          width: 760,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
            children: [
              Text(b.name, style: const TextStyle(color: K.muted)),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (final (label, t) in [
                    ('Till today', all),
                    ('H1', b.halfTally(traineeId, b.h1)),
                    ('H2', b.halfTally(traineeId, b.h2)),
                  ])
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: InkBox(
                          shadow: 2,
                          color: t != null && t.short ? R.absentBg : K.paper,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Column(
                            children: [
                              Text(
                                t == null ? '–' : pct(t.percent),
                                style: K.serifStyle(24),
                              ),
                              Text(label, style: K.label),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                '80% is needed in H1 and in H2.',
                style: TextStyle(color: K.muted, fontSize: 13),
              ),
              const SizedBox(height: 14),
              Table(
                border: TableBorder.all(color: R.rule),
                columnWidths: const {0: FlexColumnWidth(2)},
                children: [
                  TableRow(
                    decoration: const BoxDecoration(color: R.offBg),
                    children: [
                      cell('Month', bold: true),
                      cell('P', bold: true),
                      cell('A', bold: true),
                      cell('%', bold: true),
                      cell('Till now', bold: true),
                    ],
                  ),
                  for (final (name, m, c) in rows)
                    TableRow(
                      children: [
                        cell(name),
                        cell('${m.present}'),
                        cell(
                          '${m.absent}',
                          color: m.absent > 0 ? R.maroon : null,
                        ),
                        cell(pct(m.percent)),
                        cell(
                          pct(c.percent),
                          bold: true,
                          color: c.short ? R.maroon : K.green,
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
