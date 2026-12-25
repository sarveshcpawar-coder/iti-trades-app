import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:iti_trades/models/content.dart';
import 'package:iti_trades/models/pdf_index.dart';
import 'package:iti_trades/widgets/pdf_view.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('every PDF of the app has its page list', () {
    for (final trade in contentLibrary.values) {
      for (final c in trade.values.expand((l) => l)) {
        if (!c.isPdf) continue;
        final i = pdfIndex[c.asset];
        expect(i, isNotNull, reason: 'Run tool/pdf_index.py for ${c.asset}');
        expect(i!.starts.last, lessThan(i.pages));
        for (var k = 1; k < i.starts.length; k++) {
          expect(i.starts[k], greaterThanOrEqualTo(i.starts[k - 1]));
        }
      }
    }
    final p = pdfIndex['docs/Plumber_Lesson_Plans.pdf']!;
    expect((p.pages, p.starts.length, p.starts[1]), (178, 81, 4));
    expect((p.partAt(0), p.partAt(3), p.partAt(4)), (0, 1, 2));
  });

  for (final size in const [Size(360, 740), Size(1366, 700)]) {
    testWidgets('slider and "Go to plan" at $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final drawn = <int>[];
      final real = PdfPages.draw;
      PdfPages.draw = (_, page, _) {
        drawn.add(page);
        final r = ui.PictureRecorder();
        Canvas(r);
        return Future.value(r.endRecording().toImageSync(2, 3));
      };
      addTearDown(() => PdfPages.draw = real);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PdfPages(
              bytes: Uint8List(0),
              index: pdfIndex['docs/Plumber_Lesson_Plans.pdf']!,
              title: 'Plans',
            ),
          ),
        ),
      );
      Future<void> settle() async {
        for (var i = 0; i < 12; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      await settle();
      expect(find.text('Page 1 of 178'), findsOneWidget);
      expect(drawn.length, lessThan(5));

      await tester.tap(find.byKey(const Key('goToPart')));
      await settle();
      await tester.ensureVisible(find.byKey(const Key('part-60')));
      await tester.tap(find.byKey(const Key('part-60')));
      await settle();
      final at = pdfIndex['docs/Plumber_Lesson_Plans.pdf']!.starts[59];
      expect(find.text('Page ${at + 1} of 178'), findsOneWidget);
      expect(find.byKey(Key('pdfPage-$at')), findsOneWidget);
      expect(drawn, contains(at));

      // To the end with the slider: the pages between are not drawn.
      await tester.drag(
        find.byKey(const Key('pageSlider')),
        const Offset(2000, 0),
      );
      await settle();
      expect(find.text('Page 178 of 178'), findsOneWidget);
      expect(drawn, contains(177));
      expect(drawn.length, lessThan(25));

      // On a laptop the middle of the page is above the screen.
      await tester.tapAt(Offset(size.width / 2, size.height / 2));
      await settle();
      expect(find.text('Page 178'), findsOneWidget);
    });
  }
}
