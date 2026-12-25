import 'package:material_ui/material_ui.dart' hide Text;

import '../../l10n/tr.dart';
import '../../models/catalog.dart';
import '../../models/register.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../../widgets/print_capture.dart';
import '../../widgets/register_paper.dart';
import 'day_settings.dart';

/// The monthly attendance register, laid out like the Excel sheet, with a
/// Print button.
class MonthSheetScreen extends StatefulWidget {
  const MonthSheetScreen({super.key, required this.batch, required this.month});
  final Batch batch;
  final DateTime month;

  @override
  State<MonthSheetScreen> createState() => _MonthSheetScreenState();
}

class _MonthSheetScreenState extends State<MonthSheetScreen> {
  late DateTime _m = DateTime(widget.month.year, widget.month.month);
  final _print = GlobalKey();

  @override
  Widget build(BuildContext context) => _page(context, AppScope.of(context));

  Widget _page(BuildContext context, AppState _) => Scaffold(
    backgroundColor: R.paper,
    body: Column(
      children: [
        RegisterHeader(
          titleMr: 'मासिक हजेरी पत्रक',
          title: 'Attendance',
          lines: [widget.batch.name],
          onBack: () => Navigator.of(context).pop(),
          actions: [
            IconButton(
              tooltip: tr(context, 'Previous month'),
              onPressed: () =>
                  setState(() => _m = DateTime(_m.year, _m.month - 1)),
              icon: const Icon(Icons.chevron_left, color: Colors.white),
            ),
            Text(
              '${monthsEn[_m.month - 1]} ${_m.year}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
            IconButton(
              tooltip: tr(context, 'Next month'),
              onPressed: () =>
                  setState(() => _m = DateTime(_m.year, _m.month + 1)),
              icon: const Icon(Icons.chevron_right, color: Colors.white),
            ),
            const SizedBox(width: 6),
            FilledButton.icon(
              key: const Key('printMonth'),
              style: FilledButton.styleFrom(
                backgroundColor: R.gold,
                foregroundColor: K.ink,
              ),
              onPressed: () => printBoundary(
                _print,
                name:
                    '${widget.batch.name} ${monthsEn[_m.month - 1]} ${_m.year}',
              ),
              icon: const Icon(Icons.print),
              label: const Text('Print'),
            ),
          ],
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 10, 20, 0),
          child: Text(
            'Tap a yellow date to mark everyone present. Then tap a box to '
            'switch P and A. Tap a done date to set a holiday or your leave.',
            style: TextStyle(color: K.muted, fontSize: 13),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: RepaintBoundary(
                key: _print,
                child: MonthSheet(
                  batch: widget.batch,
                  month: _m,
                  onTapDay: (d) {
                    final b = widget.batch;
                    if (b.kindOf(d) == DayKind.working &&
                        !b.isMarked(d) &&
                        !d.isAfter(dateOnly(DateTime.now()))) {
                      b.markAllPresent(d);
                      AppScope.of(context).saveRegister();
                    } else {
                      showDaySettings(context, b, d);
                    }
                  },
                  onTapCell: (d, t) {
                    final b = widget.batch;
                    final now = b.mark(d, t.id);
                    if (d.isAfter(dateOnly(DateTime.now()))) {
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          const SnackBar(
                            content: Text(
                              'This day has not come yet. Attendance can be '
                              'marked on the day itself.',
                            ),
                          ),
                        );
                      return;
                    }
                    if (!b.isMarked(d)) {
                      b.markAllPresent(d);
                    } else {
                      // Someone who joined later has no mark yet: P first.
                      b.setAbsent(d, t.id, now == 'P');
                    }
                    AppScope.of(context).saveRegister();
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

const _sr = 30.0, _name = 160.0, _day = 25.0, _num = 36.0, _pc = 52.0;

/// The printable sheet itself.
class MonthSheet extends StatelessWidget {
  const MonthSheet({
    super.key,
    required this.batch,
    required this.month,
    this.onTapDay,
    this.onTapCell,
  });
  final Batch batch;
  final DateTime month;

  /// Tapping a date: mark everyone present, or change the day.
  final void Function(DateTime day)? onTapDay;

  /// Tapping a trainee's box for a day: switch P and A.
  final void Function(DateTime day, Trainee t)? onTapCell;

  @override
  Widget build(BuildContext context) {
    final b = batch;
    final n = DateTime(month.year, month.month + 1, 0).day;
    final dates = [
      for (var i = 1; i <= n; i++) DateTime(month.year, month.month, i),
    ];
    final trade = trades.where((t) => t.id == b.tradeId).firstOrNull;
    final width = _sr + _name + n * _day + _num * 3 + _pc * 2;

    Widget cell(
      String text, {
      double w = _day,
      double h = 26,
      Color? bg,
      bool bold = false,
      Color color = K.ink,
      double size = 11,
      Alignment align = Alignment.center,
    }) => Container(
      width: w,
      height: h,
      alignment: align,
      padding: const EdgeInsets.symmetric(horizontal: 3),
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: R.line, width: 0.6),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.clip,
        style: TextStyle(
          fontSize: size,
          fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
          color: color,
        ),
      ),
    );

    bool off(DateTime d) =>
        b.kindOf(d) != DayKind.working || d.isBefore(b.start);
    const wdEn = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      width: width + 32,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (b.institute.isNotEmpty)
            Center(
              child: Text(
                b.institute,
                style: K.mrStyle(17, color: K.ink, weight: FontWeight.w800),
              ),
            ),
          Center(
            child: Text(
              'हजेरी पत्रक / ATTENDANCE REGISTER',
              style: K.serifStyle(18),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                'TRADE: ${trade?.name.toUpperCase() ?? b.tradeId}',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
              const SizedBox(width: 24),
              Text(
                'BATCH: ${b.name}',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              Text(
                'MONTH: ${monthsEn[month.month - 1].toUpperCase()}  ${month.year}'
                '   (01/${month.month.toString().padLeft(2, '0')} TO '
                '$n/${month.month.toString().padLeft(2, '0')})',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Day numbers
          Row(
            children: [
              cell('SR.', w: _sr, bold: true, size: 9),
              cell('NAME OF TRAINEE', w: _name, bold: true, size: 10),
              for (final d in dates)
                GestureDetector(
                  key: Key('day_${d.day}'),
                  onTap: onTapDay == null || d.isBefore(b.start)
                      ? null
                      : () => onTapDay!(d),
                  child: cell(
                    '${d.day}',
                    bold: true,
                    bg: off(d)
                        ? R.offBg
                        : onTapDay != null &&
                              !b.isMarked(d) &&
                              !d.isAfter(dateOnly(DateTime.now()))
                        ? const Color(0xFFFFF3C4)
                        : null,
                  ),
                ),
              cell('DAYS', w: _num, bold: true, size: 9),
              cell('P', w: _num, bold: true),
              cell('A', w: _num, bold: true),
              cell('%', w: _pc, bold: true),
              cell('TILL NOW', w: _pc, bold: true, size: 8.5),
            ],
          ),
          // Weekdays
          Row(
            children: [
              cell('', w: _sr),
              cell('', w: _name),
              for (final d in dates)
                cell(
                  wdEn[d.weekday - 1],
                  bg: off(d) ? R.offBg : null,
                  size: 9.5,
                ),
              cell('', w: _num),
              cell('', w: _num),
              cell('', w: _num),
              cell('', w: _pc),
              cell('', w: _pc),
            ],
          ),
          // Instructor's own row and holiday names
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              cell('', w: _sr, h: 74),
              cell(
                'शिल्प निदेशक / सुट्टी',
                w: _name,
                h: 74,
                size: 10.5,
                bold: true,
                align: Alignment.centerLeft,
              ),
              for (final d in dates)
                Container(
                  width: _day,
                  height: 74,
                  decoration: BoxDecoration(
                    color: off(d) ? R.offBg : null,
                    border: Border.all(color: R.line, width: 0.6),
                  ),
                  child: RotatedBox(
                    quarterTurns: 3,
                    child: Center(
                      child: Text(
                        d.isBefore(b.start)
                            ? ''
                            : b.kindOf(d) != DayKind.working
                            ? b.offLabel(d)
                            : b.statusOf(d).code,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: K.mr,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: b.kindOf(d) == DayKind.working
                              ? R.maroon
                              : K.ink,
                        ),
                      ),
                    ),
                  ),
                ),
              cell('', w: _num, h: 74),
              cell('', w: _num, h: 74),
              cell('', w: _num, h: 74),
              cell('', w: _pc, h: 74),
              cell('', w: _pc, h: 74),
            ],
          ),
          for (final (i, t) in b.trainees.indexed)
            Builder(
              builder: (_) {
                final m = b.monthTally(t.id, month.year, month.month);
                final c = b.carriedTally(t.id, month.year, month.month);
                return Row(
                  children: [
                    cell('${i + 1}', w: _sr),
                    cell(
                      t.name.toUpperCase(),
                      w: _name,
                      align: Alignment.centerLeft,
                      size: 10.5,
                    ),
                    for (final d in dates)
                      Builder(
                        builder: (_) {
                          final mk = b.mark(d, t.id);
                          return GestureDetector(
                            key: Key('cell_${d.day}_${t.id}'),
                            onTap: onTapCell == null || off(d)
                                ? null
                                : () => onTapCell!(d, t),
                            child: cell(
                              off(d) ? '' : (mk ?? ''),
                              bg: off(d)
                                  ? R.offBg
                                  : mk == 'A'
                                  ? R.absentBg
                                  : null,
                              bold: true,
                              color: mk == 'A' ? R.maroon : K.green,
                            ),
                          );
                        },
                      ),
                    cell('${m.days}', w: _num),
                    cell('${m.present}', w: _num),
                    cell('${m.absent}', w: _num),
                    cell(
                      pct(m.percent),
                      w: _pc,
                      bold: true,
                      color: m.short ? R.maroon : K.ink,
                    ),
                    cell(
                      pct(c.percent),
                      w: _pc,
                      bold: true,
                      color: c.short ? R.maroon : K.ink,
                    ),
                  ],
                );
              },
            ),
          const SizedBox(height: 10),
          const Text(
            'P = Present, A = Absent. % = P ÷ (P + A) × 100. Till now = from '
            'the start of the batch to the end of this month. Minimum 80%.',
            style: TextStyle(fontSize: 10, color: K.muted),
          ),
          const SizedBox(height: 36),
          Row(
            children: [
              for (final s in const [
                'शिल्प निदेशक सही',
                'गटनिदेशक सही',
                'प्राचार्य सही',
              ])
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 24),
                    padding: const EdgeInsets.only(top: 4),
                    decoration: const BoxDecoration(
                      border: Border(top: BorderSide(color: R.line)),
                    ),
                    child: Text(
                      s,
                      textAlign: TextAlign.center,
                      style: K.mrStyle(12, color: K.ink),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
