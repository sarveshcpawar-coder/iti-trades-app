import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:iti_trades/models/catalog.dart';
import 'package:iti_trades/models/content.dart';
import 'package:iti_trades/models/video_manifest.dart';

void main() {
  test('videos.json puts Bunny videos under the trade', () {
    expect(applyVideoManifest(File('assets/videos.json').readAsStringSync()), isTrue);
    final v = contentFor('plumber', ModuleKind.videos, 1);
    expect(v, isNotEmpty);
    expect(v.first.isBunny, isTrue);
    expect(v.first.bunnyId, 'fb4051a0-c731-4d0b-8ced-ea27eb9d16ec');
    expect(applyVideoManifest('not json'), isFalse);
    expect(contentFor('plumber', ModuleKind.videos, 1), isNotEmpty);
  });
}
