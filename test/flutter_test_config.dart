import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Load the app's real fonts so layout tests measure text as on a phone.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final mukta = FontLoader('Mukta');
  for (final w in ['400', '600', '800']) {
    final bytes = File('assets/fonts/Mukta-$w.ttf').readAsBytesSync();
    mukta.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await mukta.load();
  await testMain();
}
