import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Load the app's real fonts so layout tests measure text as on a phone.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final families = <String, List<String>>{};
  for (final f in Directory('assets/fonts').listSync()) {
    final name = f.uri.pathSegments.last;
    if (!name.endsWith('.ttf')) continue;
    families.putIfAbsent(name.split('-').first, () => []).add(f.path);
  }
  for (final e in families.entries) {
    final loader = FontLoader(e.key);
    for (final path in e.value) {
      final bytes = File(path).readAsBytesSync();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await loader.load();
  }
  await testMain();
}
