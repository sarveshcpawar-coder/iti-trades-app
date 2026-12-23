import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import '../state/app_state.dart';
import '../theme.dart';

/// Shows an online PDF page by page, with a Print button. The first opening
/// downloads it. Sharing and saving the file are switched off so the
/// documents are not easy to copy.
class PdfView extends StatefulWidget {
  const PdfView({super.key, required this.path, required this.title});
  final String path;
  final String title;

  /// Tests set this to false: page drawing needs a real phone or browser.
  static bool drawPages = true;

  @override
  State<PdfView> createState() => _PdfViewState();
}

class _PdfViewState extends State<PdfView> {
  Future<Uint8List>? _pdf;

  Future<Uint8List> _load() => AppScope.of(context).documents.load(widget.path);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _pdf ??= _load();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List>(
      future: _pdf,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const _Message(
            top: CircularProgressIndicator(color: K.green),
            title: 'Opening the PDF…',
            text:
                'The first time, it is downloaded from the internet. After '
                'that it opens without internet on this phone.',
          );
        }
        final bytes = snap.data;
        if (bytes == null) {
          return _Message(
            top: const Icon(Icons.cloud_off, size: 48, color: K.muted),
            title: 'Could not download this PDF',
            text: 'Check your internet connection and try again.',
            onRetry: () => setState(() {
              _pdf = _load();
            }),
          );
        }
        if (!PdfView.drawPages) return Text('PDF ${bytes.length}');
        return PdfPreview(
          build: (_) => bytes,
          pdfFileName: '${widget.title}.pdf',
          allowSharing: false,
          allowPrinting: true,
          canChangePageFormat: false,
          canChangeOrientation: false,
          canDebug: false,
          maxPageWidth: 900,
        );
      },
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.top,
    required this.title,
    required this.text,
    this.onRetry,
  });
  final Widget top;
  final String title;
  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          top,
          const SizedBox(height: 18),
          Text(title, textAlign: TextAlign.center, style: K.serifStyle(20)),
          const SizedBox(height: 8),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(color: K.muted),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 18),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: K.green),
              onPressed: onRetry,
              child: const Text('Try again'),
            ),
          ],
        ],
      ),
    ),
  );
}
