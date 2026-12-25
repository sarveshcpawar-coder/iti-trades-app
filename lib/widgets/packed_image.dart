import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart' show compute;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// A drawn page for a PDF, packed as soon as it is made.
///
/// The PDF package's own images stay unpacked in memory until the file is
/// saved, about 9 MB for each page. A year's diary then needs more than a
/// cheap phone has, and Android closes the app.
class PackedImage extends pw.ImageProvider {
  PackedImage._(this._data, int width, int height)
    : super(width, height, PdfImageOrientation.topLeft, null);

  final Uint8List _data;

  /// Bytes this page takes.
  int get length => _data.length;

  /// Packs [image], without losing detail, and disposes it.
  static Future<PackedImage> of(ui.Image image) async {
    final (w, h) = (image.width, image.height);
    final raw = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return PackedImage._(await compute(_pack, raw!.buffer.asUint8List()), w, h);
  }

  /// RGBA to packed RGB. The pages are opaque.
  static Uint8List _pack(Uint8List rgba) {
    final rgb = Uint8List(rgba.length ~/ 4 * 3);
    for (var i = 0, o = 0; i < rgba.length; i += 4) {
      rgb[o++] = rgba[i];
      rgb[o++] = rgba[i + 1];
      rgb[o++] = rgba[i + 2];
    }
    return Uint8List.fromList(const ZLibEncoder().encode(rgb));
  }

  // The one PDF image that takes bytes as they are. It is written for JPEG,
  // so the kind of packing is set to ours.
  @override
  PdfImage buildImage(pw.Context context, {int? width, int? height}) =>
      PdfImage.jpegStream(
        context.document,
        width: this.width!,
        height: this.height!,
        length: _data.length,
        write: (s) => s.putBytes(_data),
      )..params['/Filter'] = const PdfName('/FlateDecode');
}
