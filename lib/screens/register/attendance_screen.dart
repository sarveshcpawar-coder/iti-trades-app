import 'package:material_ui/material_ui.dart' hide Text;

import '../../l10n/tr.dart';
import '../../models/register.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../../widgets/layout.dart';
import '../../widgets/register_paper.dart';
import 'day_settings.dart';

/// Marks one day's attendance: tap "All present", then tap the few absent.
class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key, required this.batch, required this.date});
  final Batch batch;
  final DateTime date;

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  late DateTime _d = dateOnly(widget.date);

  Batch get b => widget.batch;

  void _go(int days) => setState(() => _d = _d.add(Duration(days: days)));

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final working = b.kindOf(_d) == DayKind.working;
    final marked = b.isMarked(_d);
    final absent = b.count(_d, 'A');
    final present = b.count(_d, 'P');
    final beforeStart = _d.isBefore(b.start);
    final future = _d.isAfter(dateOnly(DateTime.now()));
    return Scaffold(
      backgroundColor: R.paper,
      body: RegisterPaper(
        child: Column(
          children: [
            RegisterHeader(
              titleMr: 'दैनिक हजेरी',
              title: 'Daily attendance',
              lines: [b.name, if (b.institute.isNotEmpty) b.institute],
              onBack: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: MaxWidth(
                width: 760,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(0, 6, 0, 40),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 4, 12, 0),
                      child: Row(
                        children: [
                          IconButton(
                            key: const Key('prevDay'),
                            tooltip: tr(context, 'Previous day'),
                            onPressed: () => _go(-1),
                            icon: const Icon(Icons.chevron_left),
                          ),
                          Expanded(
                            child: InkWell(
                              onTap: () async {
                                final p = await showDatePicker(
                                  context: context,
                                  initialDate: _d,
                                  firstDate: DateTime(2020),
                                  lastDate: DateTime(2035),
                                );
                                if (p != null) setState(() => _d = p);
                              },
                              child: Column(
                                children: [
                                  Text(
                                    weekdayMr(_d),
                                    style: K.mrStyle(14, color: K.green),
                                  ),
                                  Text(dmy(_d), style: K.serifStyle(24)),
                                ],
                              ),
                            ),
                          ),
                          IconButton(
                            key: const Key('nextDay'),
                            tooltip: tr(context, 'Next day'),
                            onPressed: () => _go(1),
                            icon: const Icon(Icons.chevron_right),
                          ),
                        ],
                      ),
                    ),
                    if (beforeStart)
                      const Padding(
                        padding: EdgeInsets.fromLTRB(28, 12, 20, 0),
                        child: Text(
                          'This date is before the batch started.',
                          style: TextStyle(color: K.muted),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(28, 10, 20, 0),
                      child: DaySettings(batch: b, date: _d),
                    ),
                    if (working && future)
                      const Padding(
                        padding: EdgeInsets.fromLTRB(28, 22, 20, 0),
                        child: Text(
                          'This day has not come yet. Attendance can be '
                          'marked on the day itself. A holiday or your leave '
                          'can be set now.',
                          key: Key('futureDay'),
                          style: TextStyle(color: K.muted),
                        ),
                      )
                    else if (working) ...[
                      RegisterSection(
                        'प्रशिक्षणार्थी (Trainees)',
                        trailing: Text(
                          marked ? 'P $present · A $absent' : 'Not marked yet',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: marked ? K.green : R.maroon,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(28, 4, 16, 8),
                        child: Row(
                          children: [
                            FilledButton.icon(
                              key: const Key('allPresent'),
                              style: FilledButton.styleFrom(
                                backgroundColor: K.green,
                              ),
                              onPressed: b.trainees.isEmpty
                                  ? null
                                  : () {
                                      b.markAllPresent(_d);
                                      app.saveRegister();
                                    },
                              icon: const Icon(Icons.done_all),
                              label: const Text('All present'),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Text(
                                'Then tap only the absent trainees.',
                                style: TextStyle(color: K.muted, fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                      ),
                      for (final (i, t) in b.trainees.indexed)
                        _TraineeRow(
                          sr: i + 1,
                          trainee: t,
                          mark: b.mark(_d, t.id),
                          onTap: () {
                            final now = b.mark(_d, t.id);
                            final joinedLater = now == null && b.isMarked(_d);
                            if (!b.isMarked(_d)) b.markAllPresent(_d);
                            b.setAbsent(_d, t.id, now != 'A' && !joinedLater);
                            app.saveRegister();
                          },
                        ),
                      if (b.trainees.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(28),
                          child: Text('Add trainees to this batch first.'),
                        ),
                    ] else
                      Padding(
                        padding: const EdgeInsets.fromLTRB(28, 22, 20, 0),
                        child: Text(
                          '${b.offLabel(_d)}: no attendance today.',
                          style: K.mrStyle(17, color: R.maroon),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TraineeRow extends StatelessWidget {
  const _TraineeRow({
    required this.sr,
    required this.trainee,
    required this.mark,
    required this.onTap,
  });
  final int sr;
  final Trainee trainee;
  final String? mark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      height: 52,
      padding: const EdgeInsets.fromLTRB(28, 0, 16, 0),
      decoration: BoxDecoration(
        color: mark == 'A' ? R.absentBg : null,
        border: const Border(bottom: BorderSide(color: R.rule)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 34,
            child: Text(
              '$sr',
              style: const TextStyle(
                color: K.muted,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              trainee.name,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
            ),
          ),
          MarkBox(mark, key: Key('mark_${trainee.id}'), onTap: onTap),
        ],
      ),
    ),
  );
}
