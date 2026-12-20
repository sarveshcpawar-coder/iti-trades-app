import 'package:material_ui/material_ui.dart';

import '../../models/catalog.dart';
import '../../models/register.dart';
import '../../models/split_up.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../../widgets/print_capture.dart';
import '../../widgets/register_paper.dart';
import 'day_settings.dart';

/// The weekly daily diary (दैनंदिनी), filled from the split-up and linked to
/// attendance: holidays and the instructor's leave come from the same days,
/// and a trainee's diary shows the days they were absent.
class DiaryScreen extends StatefulWidget {
  const DiaryScreen({super.key, required this.batch, this.date});
  final Batch batch;
  final DateTime? date;

  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

DateTime mondayOf(DateTime d) =>
    dateOnly(d).subtract(Duration(days: d.weekday - DateTime.monday));

class _DiaryScreenState extends State<DiaryScreen> {
  late DateTime _mon = mondayOf(widget.date ?? DateTime.now());
  String? _trainee; // null: the instructor's diary
  final _print = GlobalKey();
  late final Future<List<SplitDay>> _split = loadSplitUp(widget.batch.tradeId);

  Batch get b => widget.batch;

  @override
  Widget build(BuildContext context) {
    AppScope.of(context);
    final week = (_mon.difference(mondayOf(b.start)).inDays ~/ 7) + 1;
    return Scaffold(
      backgroundColor: R.paper,
      body: Column(
        children: [
          RegisterHeader(
            titleMr: 'दैनंदिनी',
            title: 'Daily diary',
            lines: [b.name],
            onBack: () => Navigator.of(context).pop(),
            actions: [
              FilledButton.icon(
                key: const Key('printDiary'),
                style: FilledButton.styleFrom(
                  backgroundColor: R.gold,
                  foregroundColor: K.ink,
                ),
                onPressed: () =>
                    printBoundary(_print, name: '${b.name} diary week $week'),
                icon: const Icon(Icons.print),
                label: const Text('Print'),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                IconButton(
                  key: const Key('prevWeek'),
                  tooltip: 'Previous week',
                  onPressed: () => setState(
                    () => _mon = _mon.subtract(const Duration(days: 7)),
                  ),
                  icon: const Icon(Icons.chevron_left),
                ),
                Text(
                  'आठवडा $week · ${dm(_mon)} – ${dm(_mon.add(const Duration(days: 5)))}',
                  style: K.mrStyle(15, color: K.ink, weight: FontWeight.w800),
                ),
                IconButton(
                  key: const Key('nextWeek'),
                  tooltip: 'Next week',
                  onPressed: () =>
                      setState(() => _mon = _mon.add(const Duration(days: 7))),
                  icon: const Icon(Icons.chevron_right),
                ),
                TextButton(
                  onPressed: () =>
                      setState(() => _mon = mondayOf(DateTime.now())),
                  child: const Text('This week'),
                ),
                DropdownButton<String?>(
                  key: const Key('diaryView'),
                  value: _trainee,
                  onChanged: (v) => setState(() => _trainee = v),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('Instructor diary'),
                    ),
                    for (final t in b.trainees)
                      DropdownMenuItem(
                        value: t.id,
                        child: Text('Trainee: ${t.name}'),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<SplitDay>>(
              future: _split,
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final split = snap.data!;
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: RepaintBoundary(
                      key: _print,
                      child: _DiaryPage(
                        batch: b,
                        monday: _mon,
                        week: week,
                        split: split,
                        traineeId: _trainee,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _DiaryPage extends StatelessWidget {
  const _DiaryPage({
    required this.batch,
    required this.monday,
    required this.week,
    required this.split,
    required this.traineeId,
  });
  final Batch batch;
  final DateTime monday;
  final int week;
  final List<SplitDay> split;
  final String? traineeId;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final b = batch;
    final map = b.splitMap(split.length);
    final trade = trades.where((t) => t.id == b.tradeId).firstOrNull;
    final trainee = b.trainees.where((t) => t.id == traineeId).firstOrNull;
    final today = map.entries
        .where((e) => !parseIso(e.key).isAfter(DateTime.now()))
        .fold<int>(0, (m, e) => e.value + 1 > m ? e.value + 1 : m);
    const cols = [130.0, 230.0, 230.0, 170.0, 110.0];
    Widget head(String t, double w) => Container(
      width: w,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3C4),
        border: Border.all(color: R.line, width: 0.8),
      ),
      child: Text(
        t,
        textAlign: TextAlign.center,
        style: K.mrStyle(13, color: K.ink, weight: FontWeight.w800),
      ),
    );
    Widget box(double w, Widget child, {Color? bg}) => Container(
      width: w,
      constraints: const BoxConstraints(minHeight: 78),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: R.line, width: 0.8),
      ),
      child: child,
    );

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (b.institute.isNotEmpty)
            Text(
              b.institute,
              style: K.mrStyle(15, color: K.ink, weight: FontWeight.w800),
            ),
          Wrap(
            spacing: 22,
            children: [
              if (trainee != null)
                Text('प्रशिक्षणार्थी :- ${trainee.name}', style: _hs),
              Text(
                'व्यवसाय :- ${trade?.nameMr ?? ''} (${trade?.name ?? ''})',
                style: _hs,
              ),
              Text('बॅच :- ${b.name}', style: _hs),
              Text('आठवडा क्र. :- $week', style: _hs),
            ],
          ),
          if (split.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 6),
              child: Text(
                'Split-up: $today / ${split.length} days done'
                '${traineeId == null ? ' · Comp off balance: ${b.compOffBalance}' : ''}',
                style: const TextStyle(fontSize: 11.5, color: K.muted),
              ),
            ),
          Row(
            children: [
              head('वार व दिनांक', cols[0]),
              head('सैद्धांतिक (Theory)', cols[1]),
              head('प्रात्यक्षिक (Practical)', cols[2]),
              head('इतर कामे', cols[3]),
              head('शेरा', cols[4]),
            ],
          ),
          for (var i = 0; i < 6; i++)
            Builder(
              builder: (_) {
                final d = monday.add(Duration(days: i));
                final l = b.diary(d, split, map, traineeId: traineeId);
                final off = !l.teaching && !l.selfStudy;
                final bg = d.isBefore(b.start)
                    ? R.offBg
                    : l.remark.contains('Absent')
                    ? R.absentBg
                    : off
                    ? R.offBg
                    : null;
                final rec = b.recordOf(d);
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      box(
                        cols[0],
                        InkWell(
                          key: Key('diaryDay_${isoDate(d)}'),
                          onTap: traineeId == null && !d.isBefore(b.start)
                              ? () => showDaySettings(context, b, d)
                              : null,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                weekdayMr(d),
                                style: K.mrStyle(
                                  13.5,
                                  color: K.ink,
                                  weight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                dmy(d),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: K.muted,
                                ),
                              ),
                              if (traineeId == null && !d.isBefore(b.start))
                                const Text(
                                  'Tap to change day',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: K.green2,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        bg: bg,
                      ),
                      box(cols[1], _lesson(l.theory, l.splitDay), bg: bg),
                      box(cols[2], _lesson(l.practical, l.splitDay), bg: bg),
                      box(
                        cols[3],
                        traineeId == null && l.teaching
                            ? TextFormField(
                                key: Key('other_${isoDate(d)}'),
                                initialValue: rec?.otherWork ?? '',
                                maxLines: null,
                                style: const TextStyle(fontSize: 12.5),
                                decoration: const InputDecoration(
                                  isDense: true,
                                  filled: false,
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  hintText: '—',
                                ),
                                onChanged: (v) {
                                  b.edit(d).otherWork = v;
                                  b.tidy(d);
                                  app.saveRegister();
                                },
                              )
                            : Text(
                                rec?.otherWork ?? '',
                                style: const TextStyle(fontSize: 12.5),
                              ),
                        bg: bg,
                      ),
                      box(
                        cols[4],
                        Center(
                          child: Text(
                            l.remark,
                            textAlign: TextAlign.center,
                            style: K.mrStyle(
                              12.5,
                              color: l.remark.contains('Absent') || off
                                  ? R.maroon
                                  : K.green,
                              weight: FontWeight.w800,
                            ),
                          ),
                        ),
                        bg: bg,
                      ),
                    ],
                  ),
                );
              },
            ),
          const SizedBox(height: 34),
          SizedBox(
            width: cols.reduce((a, c) => a + c),
            child: Row(
              children: [
                for (final s
                    in traineeId == null
                        ? const [
                            'शिल्प निदेशक सही',
                            'गटनिदेशक सही',
                            'उपप्राचार्य / प्राचार्य सही',
                          ]
                        : const [
                            'प्रशिक्षणार्थी सही',
                            'शिल्प निदेशक सही',
                            'गटनिदेशक सही',
                          ])
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 18),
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
          ),
        ],
      ),
    );
  }

  static final _hs = K.mrStyle(13.5, color: K.ink, weight: FontWeight.w800);

  Widget _lesson(String text, int? day) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (day != null)
        Text(
          'Split-up दिवस $day',
          style: const TextStyle(fontSize: 10, color: K.muted),
        ),
      Text(
        text,
        style: K.mrStyle(12.5, color: K.ink, weight: FontWeight.w600),
      ),
    ],
  );
}
