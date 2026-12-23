import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:iti_trades/services/doc_cache_io.dart';
import 'package:iti_trades/services/documents.dart';
import 'package:iti_trades/state/app_state.dart';
import 'package:iti_trades/widgets/pdf_view.dart';
import 'package:material_ui/material_ui.dart';

final pdf = Uint8List.fromList('%PDF-1.7 test'.codeUnits);

/// Keeps files in memory, for widget tests.
class MemoryCache extends DocCache {
  final files = <String, Uint8List>{};
  @override
  Future<Uint8List?> read(String name) async => files[name];
  @override
  Future<void> write(String name, Uint8List bytes) async => files[name] = bytes;
  @override
  Future<void> clear() async => files.clear();
}

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('docs'));
  tearDown(() => dir.deleteSync(recursive: true));

  test('downloads once, then opens from the phone', () async {
    final asked = <String>[];
    Future<Uint8List> fetch(String p) async {
      asked.add(p);
      return pdf;
    }

    final cache = DocCache(folder: Directory('${dir.path}/d'));
    expect(await Documents(fetch: fetch, cache: cache).load('docs/A.pdf'), pdf);
    // The next app start has no internet.
    final offline = Documents(
      fetch: (_) async => throw const SocketException('offline'),
      cache: cache,
    );
    expect(await offline.load('docs/A.pdf'), pdf);
    expect(asked, ['docs/A.pdf']);
    await expectLater(offline.load('docs/B.pdf'), throwsException);

    await offline.clear();
    await expectLater(offline.load('docs/A.pdf'), throwsException);
  });

  test('a wrong or broken file is never kept', () async {
    final cache = DocCache(folder: dir);
    final bad = Documents(
      fetch: (_) async => Uint8List.fromList('<html>login</html>'.codeUnits),
      cache: cache,
    );
    await expectLater(bad.load('docs/A.pdf'), throwsFormatException);
    expect(await cache.read('A.pdf'), isNull);

    File('${dir.path}/A.pdf').writeAsStringSync('broken');
    final good = Documents(fetch: (_) async => pdf, cache: cache);
    expect(await good.load('docs/A.pdf'), pdf);
    expect(await cache.read('A.pdf'), pdf);
  });

  testWidgets('no internet shows Try again, which works', (tester) async {
    PdfView.drawPages = false;
    addTearDown(() => PdfView.drawPages = true);
    var online = false;
    final state = AppState(
      documents: Documents(
        cache: MemoryCache(),
        fetch: (_) async =>
            online ? pdf : throw const SocketException('offline'),
      ),
    );
    await tester.pumpWidget(
      AppScope(
        state: state,
        child: const MaterialApp(
          home: Scaffold(
            body: PdfView(path: 'docs/A.pdf', title: 'A'),
          ),
        ),
      ),
    );
    expect(find.text('Opening the PDF…'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Could not download this PDF'), findsOneWidget);

    online = true;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('PDF ${pdf.length}'), findsOneWidget);
  });
}
