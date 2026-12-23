import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

/// Keeps downloaded PDFs in the app's private folder, which other apps and
/// the phone's file manager cannot open.
class DocCache {
  DocCache({this.folder});

  /// Where to keep the files. Tests pass their own folder.
  final Directory? folder;

  Future<Directory> _dir() async =>
      folder ??
      Directory('${(await getApplicationSupportDirectory()).path}/docs');

  Future<Uint8List?> read(String name) async {
    final f = File('${(await _dir()).path}/$name');
    return await f.exists() ? await f.readAsBytes() : null;
  }

  Future<void> write(String name, Uint8List bytes) async {
    final dir = await (await _dir()).create(recursive: true);
    // Written under another name first, so that closing the app halfway never
    // leaves a broken PDF behind.
    final part = File('${dir.path}/$name.part');
    await part.writeAsBytes(bytes, flush: true);
    await part.rename('${dir.path}/$name');
  }

  Future<void> clear() async {
    final dir = await _dir();
    if (await dir.exists()) await dir.delete(recursive: true);
  }
}
