import 'dart:typed_data';

/// In a laptop browser nothing is kept: the file is downloaded each time.
class DocCache {
  DocCache({String name = 'docs'});
  Future<Uint8List?> read(String name) async => null;
  Future<void> write(String name, Uint8List bytes) async {}
  Future<void> clear() async {}
}
