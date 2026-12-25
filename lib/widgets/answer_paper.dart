import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/mock_test.dart';
import '../theme.dart';
import 'packed_image.dart';

/// What stands at the top of the answer paper besides the marks.
class PaperDetails {
  const PaperDetails({
    required this.course,
    required this.name,
    this.iti = '',
    this.instructor = '',
  });

  /// "Plumber · 1st year".
  final String course;
  final String name, iti;

  /// Empty when the trainee is not linked to an instructor.
  final String instructor;
}

/// Prints the finished test [r] with every option, the right answer and the
/// chosen one. There is no way to print a test that was not taken.
Future<void> printAnswerPaper(Result r, PaperDetails d) async {
  final bytes = await answerPaperPdf(r, d);
  await Printing.layoutPdf(
    name: r.test.title,
    format: PdfPageFormat.a4,
    onLayout: (_) => bytes,
  );
}

Future<Uint8List> answerPaperPdf(Result r, PaperDetails d) async {
  final doc = pw.Document(title: r.test.title);
  await _draw(r, d, (page) async {
    final packed = await PackedImage.of(page);
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (_) => pw.Image(packed, fit: pw.BoxFit.fill),
      ),
    );
  });
  return doc.save();
}

// A4 at 96 dots per inch, drawn at twice the size.
const _w = 794.0, _h = 1123.0, _side = 42.0, _top = 32.0, _bottom = 40.0;
const _scale = 2.0;
const _inner = _w - 2 * _side;
const _red = Color(0xFFB3261E);

/// The pages as PNG pictures.
Future<List<Uint8List>> answerPaperPages(Result r, PaperDetails d) async {
  final out = <Uint8List>[];
  await _draw(r, d, (page) async {
    final png = await page.toByteData(format: ui.ImageByteFormat.png);
    page.dispose();
    out.add(png!.buffer.asUint8List());
  });
  return out;
}

/// Draws the pages one by one for [each], which disposes them. Drawing them
/// keeps Marathi text exactly as on screen, which PDF fonts do not.
Future<void> _draw(
  Result r,
  PaperDetails d,
  Future<void> Function(ui.Image page) each,
) async {
  final pictures = <String, ui.Image>{};
  for (final q in r.questions) {
    for (final n in [q.image, ...q.optionImages]) {
      if (n.isEmpty || pictures.containsKey(n)) continue;
      try {
        final codec = await ui.instantiateImageCodec(questionPicture(n)!);
        pictures[n] = (await codec.getNextFrame()).image;
        codec.dispose();
      } catch (_) {
        // The question is still printed, without its picture.
      }
    }
  }
  final blocks = [
    _header(r, d),
    for (var i = 0; i < r.questions.length; i++) _question(r, i, pictures),
  ];

  final pages = <List<_Block>>[[]];
  var y = _top;
  for (final b in blocks) {
    if (pages.last.isNotEmpty && y + b.height > _h - _bottom) {
      pages.add([]);
      y = _top;
    }
    pages.last.add(b);
    y += b.height;
  }

  for (final (n, page) in pages.indexed) {
    final rec = ui.PictureRecorder();
    final c = Canvas(rec)
      ..scale(_scale)
      ..drawColor(Colors.white, BlendMode.src);
    var y = _top;
    for (final b in page) {
      c.save();
      c.translate(_side, y);
      b.paint(c);
      c.restore();
      y += b.height;
    }
    final foot = _text(
      [
        d.name,
        r.test.title,
        'Page ${n + 1} of ${pages.length}',
      ].where((s) => s.isNotEmpty).join(' · '),
      11,
      color: Colors.black54,
    )..layout(maxWidth: _inner);
    foot.paint(c, Offset((_w - foot.width) / 2, _h - 28));
    final pic = rec.endRecording();
    final img = await pic.toImage((_w * _scale).round(), (_h * _scale).round());
    pic.dispose();
    await each(img);
  }
  for (final p in pictures.values) {
    p.dispose();
  }
}

class _Block {
  const _Block(this.height, this.paint);
  final double height;
  final void Function(Canvas c) paint;
}

TextPainter _text(
  String s,
  double size, {
  FontWeight weight = FontWeight.w500,
  Color color = Colors.black,
  String font = K.sans,
}) => TextPainter(
  textDirection: TextDirection.ltr,
  text: TextSpan(
    text: s,
    style: TextStyle(
      fontFamily: font,
      fontFamilyFallback: K.fallback,
      fontSize: size,
      height: 1.3,
      fontWeight: weight,
      color: color,
    ),
  ),
);

Paint _line(double width, [Color color = Colors.black]) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..color = color;

_Block _header(Result r, PaperDetails d) {
  final title = _text(r.test.title, 24, font: K.serif, weight: FontWeight.w800)
    ..layout(maxWidth: _inner);
  final course = _text(d.course, 15, weight: FontWeight.w700)
    ..layout(maxWidth: _inner);
  final t = r.date;
  final time = r.seconds >= 3600
      ? '${r.seconds ~/ 3600} h ${r.seconds % 3600 ~/ 60} min'
      : '${r.seconds ~/ 60} min ${r.seconds % 60} s';
  final rows = [
    (('Name', d.name), ('Marks', '${r.right} / ${r.questions.length}')),
    (('ITI', d.iti), ('Date', '${t.day}/${t.month}/${t.year}')),
    (('Instructor', d.instructor), ('Time taken', time)),
  ];
  const split = _inner * 0.63, label = 88.0, pad = 12.0;
  final cells = [
    for (final (a, b) in rows)
      [
        for (final ((l, v), w) in [(a, split), (b, _inner - split)])
          (
            _text(l, 13, color: Colors.black54)..layout(),
            _text(
              v,
              l == 'Marks' ? 18 : 14.5,
              weight: l == 'Marks' ? FontWeight.w800 : FontWeight.w700,
            )..layout(maxWidth: w - label - 2 * pad),
          ),
      ],
  ];
  final heights = [
    for (final row in cells) row.map((c) => c.$2.height).reduce(max) + 14,
  ];
  final tableTop = title.height + course.height + 14;
  final table = heights.fold(0.0, (a, b) => a + b);
  return _Block(tableTop + table + 14, (c) {
    title.paint(c, Offset((_inner - title.width) / 2, 0));
    course.paint(c, Offset((_inner - course.width) / 2, title.height + 2));
    c.drawRect(Rect.fromLTWH(0, tableTop, _inner, table), _line(1.4));
    c.drawLine(
      Offset(split, tableTop),
      Offset(split, tableTop + table),
      _line(1),
    );
    var y = tableTop;
    for (final (i, row) in cells.indexed) {
      if (i > 0) c.drawLine(Offset(0, y), Offset(_inner, y), _line(1));
      for (final (k, (l, v)) in row.indexed) {
        final x = k * split + pad;
        l.paint(c, Offset(x, y + (heights[i] - l.height) / 2));
        v.paint(c, Offset(x + label, y + (heights[i] - v.height) / 2));
      }
      y += heights[i];
    }
  });
}

/// [en] and [mr] in the language the test was read in.
String _both(String en, String mr, QLang lang) => switch (lang) {
  _ when mr.isEmpty || mr == en => en,
  QLang.english => en,
  QLang.marathi => mr,
  QLang.both => '$en / $mr',
};

_Block _question(Result r, int i, Map<String, ui.Image> pictures) {
  final q = r.questions[i];
  final picked = r.chosen[i];
  const indent = 34.0, markBox = 22.0;
  const width = _inner - indent - markBox - 14;
  final paints = <void Function(Canvas c)>[];
  var y = 7.0;

  void add(TextPainter t, double x) {
    final at = Offset(x, y);
    paints.add((c) => t.paint(c, at));
  }

  void picture(ui.Image p, double x, double maxW, double maxH) {
    final k = min(1.0, min(maxW / p.width, maxH / p.height));
    final to = Rect.fromLTWH(x, y, p.width * k, p.height * k);
    paints.add(
      (c) => c.drawImageRect(
        p,
        Rect.fromLTWH(0, 0, p.width.toDouble(), p.height.toDouble()),
        to,
        Paint()..filterQuality = FilterQuality.medium,
      ),
    );
    y += to.height;
  }

  add(_text('${i + 1}.', 12.5, weight: FontWeight.w800)..layout(), 0);
  final showMr = r.lang != QLang.english && q.qMr.isNotEmpty;
  if (r.lang != QLang.marathi || !showMr) {
    final t = _text(q.q, 12.5, weight: FontWeight.w600)
      ..layout(maxWidth: width);
    add(t, indent);
    y += t.height;
  }
  if (showMr) {
    final t = _text(q.qMr, 12.5, font: K.mr)..layout(maxWidth: width);
    add(t, indent);
    y += t.height;
  }
  y += 3;

  // The picture stands beside the options, to save paper.
  final optionsTop = y;
  var room = width, below = 0.0;
  if (pictures[q.image] case final p?) {
    picture(p, indent + width - 250, 250, 120);
    below = y;
    y = optionsTop;
    room = width - 264;
  }

  // Two options side by side when they are short, else one below the other.
  TextPainter option(int k, double max) {
    final right = q.isRight(k), mine = picked == k;
    final text = [
      '${String.fromCharCode(65 + k)}) '
          '${_both(q.options[k], q.optionMr(k), r.lang)}',
      if (mine) '[your answer]',
    ].join('  ');
    return _text(
      text,
      12,
      weight: right || mine ? FontWeight.w800 : FontWeight.w500,
      color: right
          ? K.green
          : mine
          ? _red
          : Colors.black,
    )..layout(maxWidth: max);
  }

  const gap = 14.0;
  final half = (room - gap) / 2;
  final short = [
    for (var k = 0; k < q.options.length; k++) option(k, double.infinity),
  ].every((t) => t.width <= half);
  final step = short ? 2 : 1;
  for (var k = 0; k < q.options.length; k += step) {
    final top = y;
    var end = y;
    for (var j = k; j < min(k + step, q.options.length); j++) {
      y = top;
      final x = indent + (j - k) * (half + gap);
      final t = option(j, short ? half : room);
      add(t, x);
      if (q.isRight(j)) {
        // A tick, drawn: the fonts have none.
        final at = Offset(x - 15, y + 4);
        paints.add(
          (c) => c.drawPath(
            Path()
              ..moveTo(at.dx, at.dy + 4)
              ..lineTo(at.dx + 4, at.dy + 8)
              ..lineTo(at.dx + 11, at.dy),
            _line(2.2, K.green),
          ),
        );
      }
      y += t.height;
      if (pictures[q.optionImage(j)] case final p?) {
        y += 3;
        picture(p, x + 18, half - 18, 60);
      }
      end = max(end, y);
    }
    y = end + 1;
  }
  if (picked == null) {
    final t = _text('Not answered', 11, color: _red, weight: FontWeight.w700)
      ..layout();
    add(t, indent);
    y += t.height;
  }
  y = max(y, below) + 6;
  final height = y;
  final mark = _text(r.isRight(i) ? '1' : '0', 12.5, weight: FontWeight.w800)
    ..layout();
  return _Block(height, (c) {
    for (final p in paints) {
      p(c);
    }
    const box = Rect.fromLTWH(_inner - markBox - 2, 7, markBox, markBox);
    c.drawRect(box, _line(1.2));
    mark.paint(c, box.center - Offset(mark.width / 2, mark.height / 2));
    c.drawLine(
      Offset(0, height - 1),
      Offset(_inner, height - 1),
      _line(0.7, Colors.black26),
    );
  });
}
