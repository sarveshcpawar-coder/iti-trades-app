import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// Prints what is drawn inside the [RepaintBoundary] with [key], as one
/// A4 page. Drawing it as a picture keeps Marathi text exactly as on screen.
Future<void> printBoundary(
  GlobalKey key, {
  required String name,
  bool landscape = true,
}) async {
  final boundary =
      key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
  if (boundary == null) return;
  final image = await boundary.toImage(pixelRatio: 2.5);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  if (bytes == null) return;
  final doc = pw.Document(title: name);
  final format = landscape ? PdfPageFormat.a4.landscape : PdfPageFormat.a4;
  doc.addPage(
    pw.Page(
      pageFormat: format,
      margin: const pw.EdgeInsets.all(18),
      build: (_) => pw.Center(
        child: pw.Image(
          pw.MemoryImage(bytes.buffer.asUint8List()),
          fit: pw.BoxFit.contain,
        ),
      ),
    ),
  );
  await Printing.layoutPdf(
    name: name,
    format: format,
    onLayout: (_) => doc.save(),
  );
}
