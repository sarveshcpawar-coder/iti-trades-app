import 'package:material_ui/material_ui.dart' hide Text;

import '../../l10n/tr.dart';
import '../../models/register.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../../widgets/print_capture.dart';
import '../../widgets/register_paper.dart';
import 'day_settings.dart';

/// H1 / H2 totals per trainee, with the dates set by the instructor.
class SummaryScreen extends StatefulWidget {
  const SummaryScreen({super.key, required this.batch});
  final Batch batch;

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  final _print = GlobalKey();

  Future<void> _pick(bool first) async {
    final b = widget.batch;
    final cur = first ? b.h1 : b.h2;
    final r = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      initialDateRange: cur == null
          ? null
          : DateTimeRange(start: cur.from, end: cur.to),
      helpText: first ? 'H1 dates' : 'H2 dates',
    );
    if (r == null || !mounted) return;
    final span = DateSpan(dateOnly(r.start), dateOnly(r.end));
    first ? b.h1 = span : b.h2 = span;
    AppScope.of(context).saveRegister();
  }

  @override
  Widget build(BuildContext context) {
    AppScope.of(context);
    final b = widget.batch;
    Widget half(String label, DateSpan? s, bool first) => Expanded(
      child: OutlinedButton(
        key: Key(first ? 'pickH1' : 'pickH2'),
        onPressed: () => _pick(first),
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          side: const BorderSide(color: R.line),
          padding: const EdgeInsets.all(12),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w800, color: K.ink),
            ),
            Text(
              s == null ? 'Set dates' : '${dmy(s.from)} – ${dmy(s.to)}',
              style: const TextStyle(color: K.muted, fontSize: 12.5),
            ),
          ],
        ),
      ),
    );
    return Scaffold(
      backgroundColor: R.paper,
      body: Column(
        children: [
          RegisterHeader(
            titleMr: 'सत्रनिहाय हजेरी (H1 / H2)',
            title: 'Half-year summary',
            lines: [b.name],
            onBack: () => Navigator.of(context).pop(),
            actions: [
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: R.gold,
                  foregroundColor: K.ink,
                ),
                onPressed: () =>
                    printBoundary(_print, name: '${b.name} H1 H2 summary'),
                icon: const Icon(Icons.print),
                label: const Text('Print'),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                half('H1 (Term 1)', b.h1, true),
                const SizedBox(width: 10),
                half('H2 (Term 2)', b.h2, false),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: RepaintBoundary(
                  key: _print,
                  child: SummarySheet(batch: b),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SummarySheet extends StatelessWidget {
  const SummarySheet({super.key, required this.batch});
  final Batch batch;

  @override
  Widget build(BuildContext context) {
    final b = batch;
    Widget cell(
      String t, {
      double w = 52,
      bool bold = false,
      Color color = K.ink,
      Color? bg,
      Alignment align = Alignment.center,
      double h = 28,
    }) => Container(
      width: w,
      height: h,
      alignment: align,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: R.line, width: 0.6),
      ),
      child: Text(
        t,
        maxLines: 1,
        overflow: TextOverflow.clip,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
          color: color,
        ),
      ),
    );
    String span(DateSpan? s) =>
        s == null ? 'dates not set' : '${dmy(s.from)} – ${dmy(s.to)}';
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (b.institute.isNotEmpty)
            Text(
              b.institute,
              style: K.mrStyle(16, color: K.ink, weight: FontWeight.w800),
            ),
          Text('H1 / H2 ATTENDANCE · ${b.name}', style: K.serifStyle(17)),
          const SizedBox(height: 8),
          Row(
            children: [
              cell('', w: 30, bg: R.offBg),
              cell('', w: 180, bg: R.offBg),
              cell('H1 · ${span(b.h1)}', w: 52 * 4, bold: true, bg: R.offBg),
              cell('H2 · ${span(b.h2)}', w: 52 * 4, bold: true, bg: R.offBg),
              cell('', w: 70, bg: R.offBg),
              cell('', w: 70, bg: R.offBg),
            ],
          ),
          Row(
            children: [
              cell('SR.', w: 30, bold: true),
              cell('NAME OF TRAINEE', w: 180, bold: true),
              for (final _ in [1, 2]) ...[
                cell('Days', bold: true),
                cell('P', bold: true),
                cell('A', bold: true),
                cell('%', bold: true),
              ],
              cell('TOTAL %', w: 70, bold: true),
              cell('80% MET', w: 70, bold: true),
            ],
          ),
          for (final (i, t) in b.trainees.indexed)
            Builder(
              builder: (_) {
                final h1 = b.halfTally(t.id, b.h1);
                final h2 = b.halfTally(t.id, b.h2);
                final short = b.isShort(t.id);
                List<Widget> part(Tally? x) => [
                  cell(x == null ? '–' : '${x.days}'),
                  cell(x == null ? '–' : '${x.present}'),
                  cell(x == null ? '–' : '${x.absent}'),
                  cell(
                    pct(x?.percent),
                    bold: true,
                    color: (x?.short ?? false) ? R.maroon : K.ink,
                  ),
                ];
                return Row(
                  children: [
                    cell('${i + 1}', w: 30),
                    cell(
                      t.name.toUpperCase(),
                      w: 180,
                      align: Alignment.centerLeft,
                    ),
                    ...part(h1),
                    ...part(h2),
                    cell(pct(b.totalPercent(t.id)), w: 70, bold: true),
                    cell(
                      short ? 'NO' : 'YES',
                      w: 70,
                      bold: true,
                      color: short ? Colors.white : K.green,
                      bg: short ? R.maroon : null,
                    ),
                  ],
                );
              },
            ),
          const SizedBox(height: 8),
          const Text(
            'Total % = average of H1 % and H2 %. A trainee needs at least 80% in '
            'H1 and in H2.',
            style: TextStyle(fontSize: 10.5, color: K.muted),
          ),
        ],
      ),
    );
  }
}
