import 'dart:typed_data';

/// In a laptop browser nothing is kept: the PDF is downloaded each time.
class DocCache {
  Future<Uint8List?> read(String name) async => null;
  Future<void> write(String name, Uint8List bytes) async {}
  Future<void> clear() async {}
}
