import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart' hide Text;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../l10n/tr.dart';
import '../../models/register.dart';
import '../../models/split_up.dart';
import '../../theme.dart';
import '../../widgets/packed_image.dart';
import 'day_settings.dart' show monthsEn;
import 'diary_page.dart';

/// Asks which weeks, then makes the diary PDF and hands it to the phone to
/// save or send. In a browser it downloads. With [traineeId], that trainee's.
Future<void> downloadDiary(
  BuildContext context,
  Batch b, {
  required String? traineeId,
  required DateTime week,
}) async {
  final today = dateOnly(DateTime.now());
  // The months before this one, newest first.
  final months = [
    for (
      var m = DateTime(today.year, today.month - 1);
      !m.isBefore(DateTime(b.start.year, b.start.month));
      m = DateTime(m.year, m.month - 1)
    )
      m,
  ];
  final weeks = await showModalBottomSheet<List<DateTime>>(
    context: context,
    isScrollControlled: true,
    backgroundColor: K.cream,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (ctx) {
      Widget choice(String key, String label, DateTime from, DateTime to) {
        final list = diaryWeeks(b, from, to);
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: InkButton(
            key: Key(key),
            label:
                '$label · ${list.length} '
                '${list.length == 1 ? 'page' : 'pages'}',
            color: K.paper,
            textColor: K.ink,
            onPressed: list.isEmpty ? null : () => Navigator.of(ctx).pop(list),
          ),
        );
      }

      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Which days?', style: K.serifStyle(24)),
              const SizedBox(height: 14),
              choice(
                'pdfWeek',
                'One week',
                week,
                DateTime(week.year, week.month, week.day + 5),
              ),
              choice(
                'pdfMonth',
                'This month',
                DateTime(today.year, today.month),
                today,
              ),
              if (months.isNotEmpty) ...[
                const Text(
                  'An earlier month',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 44,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (final m in months)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: InkChip(
                            '${monthsEn[m.month - 1]} ${m.year}',
                            key: Key('pdf_${m.year}_${m.month}'),
                            onTap: () => Navigator.of(ctx).pop(
                              diaryWeeks(
                                b,
                                m,
                                DateTime(m.year, m.month + 1, 0),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              choice('pdfAll', 'From the start till today', b.start, today),
            ],
          ),
        ),
      );
    },
  );
  if (weeks == null || !context.mounted) return;
  final split = await loadSplitUp(b.tradeId);
  if (!context.mounted) return;
  final bytes = await showDialog<List<int>>(
    context: context,
    barrierDismissible: false,
    builder: (_) =>
        _Maker(batch: b, traineeId: traineeId, weeks: weeks, split: split),
  );
  if (bytes == null) return;
  final who = b.trainees.where((t) => t.id == traineeId).firstOrNull?.name;
  final name = 'Daily diary ${who ?? b.name}'.replaceAll(
    RegExp(r'[\\/:*?"<>|]'),
    '-',
  );
  await Printing.sharePdf(
    bytes: Uint8List.fromList(bytes),
    filename: '$name.pdf',
  );
}

/// The Mondays of the weeks from [from] to [to] that the batch has.
List<DateTime> diaryWeeks(Batch b, DateTime from, DateTime to) {
  final first = from.isBefore(b.start) ? b.start : from;
  return [
    for (
      var m = mondayOf(first);
      !m.isAfter(to);
      m = DateTime(m.year, m.month, m.day + 7)
    )
      // A start on Sunday has no diary day in that week.
      if (!DateTime(m.year, m.month, m.day + 5).isBefore(first)) m,
  ];
}

/// Draws each week and takes a picture of it, as a PDF writer cannot shape
/// Marathi letters. The pages are seen while they are made.
class _Maker extends StatefulWidget {
  const _Maker({
    required this.batch,
    required this.traineeId,
    required this.weeks,
    required this.split,
  });
  final Batch batch;
  final String? traineeId;
  final List<DateTime> weeks;
  final List<SplitDay> split;

  @override
  State<_Maker> createState() => _MakerState();
}

class _MakerState extends State<_Maker> {
  final _page = GlobalKey();
  int _i = 0;
  bool _stop = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _make());
  }

  Future<void> _make() async {
    // Nothing is drawn, so there is no picture to take, until the dialog has
    // faded in.
    final opening = ModalRoute.of(context)?.animation;
    while (mounted && opening != null && !opening.isCompleted) {
      await WidgetsBinding.instance.endOfFrame;
    }
    final doc = pw.Document(title: 'Daily diary');
    for (var i = 0; i < widget.weeks.length; i++) {
      if (!mounted || _stop) return;
      setState(() => _i = i);
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted || _stop) return;
      final box =
          _page.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await box.toImage(pixelRatio: 2);
      final packed = await PackedImage.of(image);
      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4.landscape,
          margin: const pw.EdgeInsets.all(18),
          build: (_) =>
              pw.Center(child: pw.Image(packed, fit: pw.BoxFit.contain)),
        ),
      );
    }
    final bytes = await doc.save(enableEventLoopBalancing: true);
    if (mounted && !_stop) Navigator.of(context).pop<List<int>>(bytes);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: K.cream,
    title: Text('Making the PDF', style: K.serifStyle(22)),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 280,
          height: 210,
          child: FittedBox(
            child: RepaintBoundary(
              key: _page,
              child: DiaryPage(
                batch: widget.batch,
                monday: widget.weeks[_i],
                week: diaryWeek(widget.batch, widget.weeks[_i]),
                split: widget.split,
                traineeId: widget.traineeId,
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text('Page ${_i + 1} of ${widget.weeks.length}'),
      ],
    ),
    actions: [
      TextButton(
        key: const Key('pdfCancel'),
        onPressed: () {
          _stop = true;
          Navigator.of(context).pop();
        },
        child: const Text('Cancel'),
      ),
    ],
  );
}
