import 'package:material_ui/material_ui.dart' hide Text;

import '../../l10n/tr.dart';
import '../../models/register.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import '../../widgets/register_paper.dart';
import '../account/join_requests.dart';
import 'attendance_screen.dart';
import 'batch_form.dart';
import 'day_settings.dart';
import 'diary_screen.dart';
import 'month_sheet.dart';
import 'summary_screen.dart';

/// The instructor's register: batches, today's attendance, monthly sheet,
/// H1 / H2 summary and the daily diary.
class RegisterTab extends StatefulWidget {
  const RegisterTab({super.key});

  @override
  State<RegisterTab> createState() => _RegisterTabState();
}

class _RegisterTabState extends State<RegisterTab> {
  int _i = 0;

  void _open(Widget w) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => w));

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final batches = app.batches;
    final header = TabHeader(
      kicker: 'हजेरी व दैनंदिनी',
      title: 'Attendance',
      trailing: InkChip(
        '+ Batch',
        key: const Key('newBatch'),
        color: K.sun,
        onTap: () => _open(const BatchFormScreen()),
      ),
    );
    if (batches.isEmpty) {
      return ListView(
        padding: const EdgeInsets.only(bottom: 120),
        children: [
          header,
          const JoinBar(),
          const EmptyState(
            art: 'emp',
            title: 'Start your register',
            text:
                'Create a batch with your trainees. Then mark attendance '
                'daily; the monthly sheet, H1 / H2 and the diary fill in '
                'by themselves.',
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: InkButton(
              key: const Key('createBatch'),
              label: 'Create a batch',
              color: K.green,
              onPressed: () => _open(const BatchFormScreen()),
            ),
          ),
        ],
      );
    }
    final b = batches[_i.clamp(0, batches.length - 1)];
    final today = dateOnly(DateTime.now());
    final working = b.kindOf(today) == DayKind.working;
    final marked = b.isMarked(today);
    final short = b.trainees.where((t) => b.isShort(t.id)).toList();
    final till = b.trainees.isEmpty
        ? null
        : b.trainees
              .map((t) => b.tally(t.id, b.start, today))
              .fold(const Tally(0, 0), (a, c) => a + c);

    Widget tool(
      IconData icon,
      Color c,
      String title,
      String sub,
      Widget to,
      Key key,
    ) => InkBox(
      key: key,
      onTap: () => _open(to),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          ModuleIcon(icon, color: c, size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: K.serifStyle(18)),
                Text(sub, style: K.mrStyle(13)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    );

    return ListView(
      padding: const EdgeInsets.only(bottom: 120),
      children: [
        header,
        const JoinBar(),
        if (batches.length > 1)
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                for (final (i, x) in batches.indexed) ...[
                  InkChip(
                    x.name,
                    on: i == _i,
                    onTap: () => setState(() => _i = i),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: InkBox(
              padding: EdgeInsets.zero,
              child: RegisterPaper(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(28, 16, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Seal(size: 44),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(b.name, style: K.serifStyle(20)),
                                Text(
                                  '${b.trainees.length} trainees · from ${dmy(b.start)}',
                                  style: const TextStyle(
                                    color: K.muted,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: tr(context, 'Edit batch'),
                            onPressed: () => _open(BatchFormScreen(batch: b)),
                            icon: const Icon(Icons.edit_outlined),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${weekdayMr(today)}, ${dmy(today)}',
                        style: K.mrStyle(
                          15,
                          color: K.ink,
                          weight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        !working
                            ? '${b.offLabel(today)}: no attendance today'
                            : marked
                            ? 'Attendance taken: ${b.count(today, 'P')} present, ${b.count(today, 'A')} absent'
                            : 'Attendance not taken yet',
                        style: TextStyle(
                          color: working && !marked ? R.maroon : K.green,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (till != null && till.percent != null)
                        Text(
                          'Batch attendance so far: ${pct(till.percent)}',
                          style: const TextStyle(color: K.muted, fontSize: 13),
                        ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          FilledButton.icon(
                            key: const Key('openSheet'),
                            style: FilledButton.styleFrom(
                              backgroundColor: K.green,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 14,
                              ),
                            ),
                            onPressed: () =>
                                _open(MonthSheetScreen(batch: b, month: today)),
                            icon: const Icon(Icons.grid_on),
                            label: const Text('Open this month'),
                          ),
                          OutlinedButton.icon(
                            key: const Key('markToday'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: K.green,
                              side: const BorderSide(
                                color: K.green,
                                width: 1.5,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 14,
                              ),
                            ),
                            onPressed: () =>
                                _open(AttendanceScreen(batch: b, date: today)),
                            icon: const Icon(Icons.fact_check_outlined),
                            label: Text(
                              marked
                                  ? 'Open today\'s attendance'
                                  : 'Mark today\'s attendance',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: LayoutBuilder(
            builder: (context, c) {
              final tools = [
                tool(
                  Icons.grid_on,
                  K.sky,
                  'Monthly sheet',
                  'मासिक हजेरी पत्रक · print',
                  MonthSheetScreen(batch: b, month: today),
                  const Key('openMonth'),
                ),
                tool(
                  Icons.menu_book,
                  K.sun,
                  'Daily diary',
                  'दैनंदिनी · from split-up',
                  DiaryScreen(batch: b),
                  const Key('openDiary'),
                ),
                tool(
                  Icons.stacked_bar_chart,
                  K.mint,
                  'H1 / H2 summary',
                  'सत्रनिहाय हजेरी · 80% check',
                  SummaryScreen(batch: b),
                  const Key('openSummary'),
                ),
              ];
              final cols = c.maxWidth > 760 ? 3 : 1;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final t in tools)
                    SizedBox(
                      width: (c.maxWidth - 12 * (cols - 1)) / cols,
                      child: t,
                    ),
                ],
              );
            },
          ),
        ),
        if (short.isNotEmpty) ...[
          const SizedBox(height: 18),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 22),
            child: Text('BELOW 80%', style: K.label),
          ),
          for (final t in short)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: InkBox(
                shadow: 0,
                color: R.absentBg,
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: R.maroon),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        t.name,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                    Text(
                      [
                        if (b.h1 != null)
                          'H1 ${pct(b.halfTally(t.id, b.h1)!.percent)}',
                        if (b.h2 != null)
                          'H2 ${pct(b.halfTally(t.id, b.h2)!.percent)}',
                        if (b.h1 == null && b.h2 == null)
                          pct(b.tally(t.id, b.start, DateTime(9999)).percent),
                      ].join(' · '),
                      style: const TextStyle(
                        color: R.maroon,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
        if (app.profile != null) ...[
          const SizedBox(height: 18),
          Text(
            app.loginEnded
                ? 'Saved only on this phone. Log in again to save it online.'
                : app.offline
                ? 'Saved on this phone. It goes online when the internet is '
                      'back.'
                : 'Saved online. Linked trainees see their own part.',
            key: const Key('syncNote'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: K.muted, fontSize: 12),
          ),
        ],
      ],
    );
  }
}
