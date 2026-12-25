import 'package:material_ui/material_ui.dart' hide Text;

import '../../l10n/tr.dart';
import '../../models/register.dart';
import '../../models/split_up.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../../widgets/class_widgets.dart';
import '../../widgets/layout.dart';
import '../../widgets/register_paper.dart';
import 'day_settings.dart';
import 'diary_page.dart';
import 'diary_pdf.dart';

/// The daily diary (दैनंदिनी), filled from the split-up and linked to
/// attendance: holidays and the instructor's leave come from the same days,
/// and a trainee's diary shows the days they were absent.
///
/// The instructor sees their own, or one trainee's. A trainee's app passes
/// [onlyTrainee] and [teacher], and shows nothing else.
class DiaryScreen extends StatefulWidget {
  const DiaryScreen({
    super.key,
    required this.batch,
    this.onlyTrainee,
    this.teacher = '',
  });
  final Batch batch;
  final String? onlyTrainee;
  final String teacher;

  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

enum _Range { week, month, all }

class _DiaryScreenState extends State<DiaryScreen> {
  DateTime _mon = mondayOf(DateTime.now());
  _Range _range = _Range.week;
  late String? _trainee = widget.onlyTrainee;
  late final Future<List<SplitDay>> _split = loadSplitUp(widget.batch.tradeId);

  /// A trainee's batch is replaced when a newer copy arrives.
  Batch get b => widget.onlyTrainee == null
      ? widget.batch
      : AppScope.of(context).myBatch ?? widget.batch;

  bool get _own => widget.onlyTrainee == null && _trainee == null;

  /// Monday to Saturday of the days to show. Everything is newest first; a
  /// week or month reads downwards.
  List<DateTime> _days() {
    final today = dateOnly(DateTime.now());
    final (from, to) = switch (_range) {
      _Range.week => (_mon, DateTime(_mon.year, _mon.month, _mon.day + 5)),
      _Range.month => (
        DateTime(today.year, today.month),
        DateTime(today.year, today.month + 1, 0),
      ),
      _Range.all => (b.start, today),
    };
    final out = [
      for (
        var d = from;
        !d.isAfter(to);
        d = DateTime(d.year, d.month, d.day + 1)
      )
        if (d.weekday != DateTime.sunday && !d.isBefore(b.start)) d,
    ];
    return _range == _Range.all ? out.reversed.toList() : out;
  }

  Widget _weekRow() => Row(
    children: [
      IconButton(
        key: const Key('prevWeek'),
        tooltip: tr(context, 'Previous week'),
        onPressed: () => setState(
          () => _mon = DateTime(_mon.year, _mon.month, _mon.day - 7),
        ),
        icon: const Icon(Icons.chevron_left),
      ),
      Expanded(
        child: InkWell(
          key: const Key('thisWeek'),
          onTap: () => setState(() => _mon = mondayOf(DateTime.now())),
          child: Text(
            'आठवडा ${diaryWeek(b, _mon)} · ${dm(_mon)} – '
            '${dm(DateTime(_mon.year, _mon.month, _mon.day + 5))}',
            textAlign: TextAlign.center,
            style: K.mrStyle(15, color: K.ink, weight: FontWeight.w800),
          ),
        ),
      ),
      IconButton(
        key: const Key('nextWeek'),
        tooltip: tr(context, 'Next week'),
        onPressed: () => setState(
          () => _mon = DateTime(_mon.year, _mon.month, _mon.day + 7),
        ),
        icon: const Icon(Icons.chevron_right),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    AppScope.of(context);
    final trainee = widget.onlyTrainee != null;
    final table = !trainee && isWide(context);
    final chips = trainee
        ? [
            for (final (r, label) in const [
              (_Range.week, 'This week'),
              (_Range.month, 'This month'),
              (_Range.all, 'All'),
            ])
              InkChip(
                label,
                key: Key('range_${r.name}'),
                on: _range == r,
                onTap: () => setState(() {
                  _range = r;
                  _mon = mondayOf(DateTime.now());
                }),
              ),
          ]
        : [
            InkChip(
              'My diary',
              key: const Key('myDiary'),
              on: _trainee == null,
              onTap: () => setState(() => _trainee = null),
            ),
            if (b.trainees.isNotEmpty)
              InkChip(
                "A trainee's diary",
                key: const Key('traineeDiary'),
                on: _trainee != null,
                onTap: () => setState(() => _trainee ??= b.trainees.first.id),
              ),
          ];
    return Scaffold(
      backgroundColor: K.cream,
      body: SafeArea(
        child: MaxWidth(
          width: table ? 1000 : 640,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ScreenTitle(
                kicker: trainee && widget.teacher.isNotEmpty
                    ? '${b.name} · ${widget.teacher}'
                    : b.name,
                title: trainee ? 'My daily diary' : 'Daily diary',
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Wrap(spacing: 8, runSpacing: 8, children: chips),
              ),
              if (!trainee && _trainee != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
                  child: DropdownButton<String>(
                    key: const Key('diaryView'),
                    isExpanded: true,
                    value: _trainee,
                    onChanged: (v) => setState(() => _trainee = v),
                    items: [
                      for (final t in b.trainees)
                        DropdownMenuItem(
                          value: t.id,
                          child: Text(t.name, overflow: TextOverflow.ellipsis),
                        ),
                    ],
                  ),
                ),
              if (!trainee)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: _weekRow(),
                )
              else
                const SizedBox(height: 10),
              Expanded(
                child: FutureBuilder<List<SplitDay>>(
                  future: _split,
                  builder: (context, snap) {
                    if (!snap.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final split = snap.data!;
                    if (table) {
                      return SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DiaryPage(
                            batch: b,
                            monday: _mon,
                            week: diaryWeek(b, _mon),
                            split: split,
                            traineeId: _trainee,
                            editable: _own,
                          ),
                        ),
                      );
                    }
                    final map = b.splitMap(split.length);
                    final days = _days();
                    if (days.isEmpty) {
                      return const Center(
                        child: Text('The batch had not started yet.'),
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 2, 20, 16),
                      itemCount: days.length,
                      itemBuilder: (_, i) => _DayCard(
                        batch: b,
                        date: days[i],
                        line: b.diary(days[i], split, map, traineeId: _trainee),
                        own: _own,
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
                child: InkButton(
                  key: const Key('diaryPdf'),
                  icon: Icons.download,
                  label: _own || trainee
                      ? 'Download my diary (PDF)'
                      : "Download this trainee's diary",
                  onPressed: () => downloadDiary(
                    context,
                    b,
                    traineeId: _trainee,
                    week: _mon,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One day on a phone: the date, how it was, and the lessons.
class _DayCard extends StatelessWidget {
  const _DayCard({
    required this.batch,
    required this.date,
    required this.line,
    required this.own,
  });
  final Batch batch;
  final DateTime date;
  final DiaryLine line;
  final bool own;

  @override
  Widget build(BuildContext context) {
    final l = line;
    final off = batch.kindOf(date) != DayKind.working;
    final absent = l.remark.contains('Absent');
    final (String pill, Color color) = off
        ? (batch.kindOf(date) == DayKind.holiday ? 'Holiday' : 'Off', R.offBg)
        : own
        ? l.splitDay != null
              ? ('Day ${l.splitDay}', K.lime)
              : (l.remark, K.sun)
        : absent
        ? ('Absent', K.pink)
        : l.remark.isNotEmpty
        ? ('Present', K.mint)
        : ('', K.paper);
    Widget part(String label, String text) => Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '${tr(context, label)}  ',
              style: const TextStyle(color: K.muted, fontSize: 12.5),
            ),
            TextSpan(
              text: text,
              style: K.mrStyle(13.5, color: K.ink, weight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
    final other = batch.recordOf(date)?.otherWork ?? '';
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkBox(
        key: Key('diaryDay_${isoDate(date)}'),
        radius: 16,
        shadow: 3,
        padding: const EdgeInsets.fromLTRB(14, 10, 12, 12),
        onTap: own
            ? () => showDaySettings(context, batch, date, diary: true)
            : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${wdEn3[date.weekday - 1]} ${dmy(date)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15.5,
                    ),
                  ),
                ),
                if (pill.isNotEmpty) Pill(pill, color: color),
              ],
            ),
            if (off)
              Text(
                own ? l.remark : batch.offLabel(date),
                style: K.mrStyle(13.5),
              ),
            if (l.theory.isNotEmpty) part('Theory', l.theory),
            if (l.practical.isNotEmpty) part('Practical', l.practical),
            if (l.note.isNotEmpty) Text(l.note, style: K.mrStyle(13)),
            if (other.isNotEmpty) part('Other', other),
          ],
        ),
      ),
    );
  }
}
