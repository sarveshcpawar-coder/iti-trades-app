import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

/// Shows a bundled PDF page by page, with a Print button. Sharing and saving
/// the file are switched off so the documents are not easy to copy.
class PdfView extends StatelessWidget {
  const PdfView({super.key, required this.asset, required this.title});
  final String asset;
  final String title;

  @override
  Widget build(BuildContext context) {
    return PdfPreview(
      build: (_) async => (await rootBundle.load(asset)).buffer.asUint8List(),
      pdfFileName: '$title.pdf',
      allowSharing: false,
      allowPrinting: true,
      canChangePageFormat: false,
      canChangeOrientation: false,
      canDebug: false,
      maxPageWidth: 900,
    );
  }
}
