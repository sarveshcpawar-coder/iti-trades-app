import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart' hide Text;
import 'package:printing/printing.dart';

import '../l10n/tr.dart';
import '../models/pdf_index.dart';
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
        final index = pdfIndex[widget.path];
        if (index != null) {
          return PdfPages(bytes: bytes, index: index, title: widget.title);
        }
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

/// Draws one page of a PDF. Tests replace it.
typedef DrawPage = Future<ui.Image> Function(
  Uint8List pdf,
  int page,
  double dpi,
);

/// A long PDF, with a page slider, "Go to plan" and Print. Only the pages on
/// the screen are drawn, so 200 pages need no more memory than two.
class PdfPages extends StatefulWidget {
  const PdfPages({
    super.key,
    required this.bytes,
    required this.index,
    required this.title,
  });
  final Uint8List bytes;
  final PdfIndex index;
  final String title;

  static DrawPage draw = (pdf, page, dpi) async =>
      (await Printing.raster(pdf, pages: [page], dpi: dpi).first).toImage();

  @override
  State<PdfPages> createState() => _PdfPagesState();
}

class _PdfPagesState extends State<PdfPages> {
  static const _gap = 12.0;
  final _scroll = ScrollController();
  final _queue = _Queue();
  int _page = 0;

  /// Height of one page with the gap below it.
  double _step = 1;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final p = _pageAt(_scroll.offset);
      if (p != _page) setState(() => _page = p);
    });
  }

  /// The page that fills the upper part of the screen.
  int _pageAt(double offset) => offset >= _scroll.position.maxScrollExtent
      ? widget.index.pages - 1
      : ((offset + _step / 3) / _step).floor().clamp(0, widget.index.pages - 1);

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _go(int page) =>
      _scroll.jumpTo(min(page * _step, _scroll.position.maxScrollExtent));

  Future<void> _choose() async {
    final i = widget.index;
    final now = i.partAt(_page);
    final page = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: K.cream,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 760),
      builder: (c) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(c).height * 0.7,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Go to ${i.part}', style: K.serifStyle(22)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final (n, at) in i.starts.indexed)
                      InkWell(
                        key: Key('part-${n + 1}'),
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => Navigator.pop(c, at),
                        child: Container(
                          width: 48,
                          height: 44,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: n + 1 == now ? K.sun : K.paper,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: K.ink, width: 2),
                          ),
                          child: FittedBox(
                            child: Text(
                              '${n + 1}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (page != null && mounted) _go(page);
  }

  Future<void> _print() => Printing.layoutPdf(
    onLayout: (_) => widget.bytes,
    name: '${widget.title}.pdf',
  );

  void _zoom(int page) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => Scaffold(
        backgroundColor: K.ink,
        appBar: AppBar(
          backgroundColor: K.ink,
          foregroundColor: Colors.white,
          title: Text('Page ${page + 1}'),
        ),
        body: InteractiveViewer(
          maxScale: 5,
          child: Center(
            child: AspectRatio(
              aspectRatio: widget.index.aspect,
              child: _PdfPage(
                widget.bytes,
                page,
                widget.index,
                _queue,
                sharp: 2,
              ),
            ),
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final i = widget.index;
    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) {
              final width = min(box.maxWidth - 24, 900.0);
              final step = width / i.aspect + _gap;
              if (step != _step) {
                // The phone was turned: stay on the same page.
                final page = _page;
                _step = step;
                if (page > 0) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) _go(page);
                  });
                }
              }
              return Scrollbar(
                controller: _scroll,
                child: ListView.builder(
                  controller: _scroll,
                  itemCount: i.pages,
                  itemExtent: step,
                  itemBuilder: (_, n) => Center(
                    child: GestureDetector(
                      onTap: () => _zoom(n),
                      child: Container(
                        key: Key('pdfPage-$n'),
                        width: width,
                        height: step - _gap,
                        color: Colors.white,
                        child: _PdfPage(widget.bytes, n, i, _queue),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        Container(
          color: K.paper,
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
          child: Column(
            children: [
              Row(
                children: [
                  Text(
                    'Page ${_page + 1} of ${i.pages}',
                    key: const Key('pageNumber'),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                  Expanded(
                    child: Slider(
                      key: const Key('pageSlider'),
                      value: _page.toDouble(),
                      max: i.pages - 1,
                      activeColor: K.green,
                      semanticFormatterCallback: (v) => 'Page ${v.round() + 1}',
                      onChanged: (v) => _go(v.round()),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const Key('goToPart'),
                      style: OutlinedButton.styleFrom(foregroundColor: K.ink),
                      onPressed: _choose,
                      icon: const Icon(Icons.format_list_numbered),
                      label: Text('Go to ${i.part}'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const Key('printPdf'),
                      style: OutlinedButton.styleFrom(foregroundColor: K.ink),
                      onPressed: _print,
                      icon: const Icon(Icons.print_outlined),
                      label: const Text('Print'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Pages are drawn one after the other.
class _Queue {
  Future<void> last = Future.value();
}

/// One page, drawn when it comes on the screen and let go when it leaves.
class _PdfPage extends StatefulWidget {
  const _PdfPage(this.pdf, this.page, this.index, this.queue, {this.sharp = 1});
  final Uint8List pdf;
  final int page;
  final PdfIndex index;
  final _Queue queue;

  /// How much finer than the screen, to zoom in.
  final double sharp;

  @override
  State<_PdfPage> createState() => _PdfPageState();
}

class _PdfPageState extends State<_PdfPage> {
  ui.Image? _image;
  bool _failed = false;
  bool _asked = false;

  void _draw(double width) {
    if (_asked) return;
    _asked = true;
    final pixels =
        width * MediaQuery.devicePixelRatioOf(context) * widget.sharp;
    final dpi = min(pixels, 2600) / (widget.index.wide ? 842 : 595) * 72;
    widget.queue.last = widget.queue.last.then((_) async {
      // Skip pages that the slider only passed by.
      await Future<void>.delayed(const Duration(milliseconds: 30));
      if (!mounted) return;
      try {
        final image = await PdfPages.draw(widget.pdf, widget.page, dpi);
        if (!mounted) return image.dispose();
        setState(() => _image = image);
      } catch (_) {
        if (mounted) setState(() => _failed = true);
      }
    });
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      _draw(box.maxWidth);
      return _image != null
          ? RawImage(image: _image, fit: BoxFit.contain)
          : ColoredBox(
              color: Colors.white,
              child: Center(
                child: Text(
                  _failed
                      ? 'This page could not be shown'
                      : '${widget.page + 1}',
                  style: const TextStyle(color: K.muted),
                ),
              ),
            );
    },
  );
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
