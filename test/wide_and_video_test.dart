import 'package:flutter_test/flutter_test.dart';
import 'package:iti_trades/main.dart';
import 'package:iti_trades/models/videos.dart';
import 'package:iti_trades/screens/video_screen.dart';
import 'package:iti_trades/state/app_state.dart';
import 'package:iti_trades/widgets/common.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const signedIn = <String, Object>{
  'user_name': 'Ravi Patil',
  'user_phone': '9876543210',
  'user_role': 'instructor',
};

Future<AppState> start(
  WidgetTester tester,
  Size size,
  double dpr, [
  Map<String, Object> prefs = signedIn,
]) async {
  tester.view.physicalSize = size * dpr;
  tester.view.devicePixelRatio = dpr;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(prefs);
  final state = AppState();
  await state.load();
  await tester.pumpWidget(KaushalyaApp(state: state));
  await tester.pumpAndSettle();
  return state;
}

void main() {
  group('YouTube links', () {
    test('reads the id from the usual link shapes', () {
      for (final l in [
        'https://www.youtube.com/watch?v=dofkBeAArjA',
        'https://youtu.be/dofkBeAArjA?si=abc',
        'youtube.com/shorts/dofkBeAArjA',
        'https://m.youtube.com/watch?v=dofkBeAArjA&t=30',
        'https://www.youtube.com/embed/dofkBeAArjA',
        'dofkBeAArjA',
      ]) {
        expect(youtubeIdFrom(l), 'dofkBeAArjA', reason: l);
      }
    });
    test('rejects other links', () {
      expect(youtubeIdFrom('https://example.com/watch?v=dofkBeAArjA'), isNull);
      expect(youtubeIdFrom('hello'), isNull);
      expect(youtubeIdFrom(''), isNull);
    });
  });

  for (final (name, size) in [
    ('laptop', const Size(1366, 768)),
    ('tablet landscape', const Size(1280, 800)),
  ]) {
    testWidgets('$name: side menu, no bottom bar, trade page fits', (
      tester,
    ) async {
      await start(tester, size, 1.5);
      expect(find.byType(InkSideNav), findsOneWidget);
      expect(find.byType(InkNavBar), findsNothing);
      await tester.tap(find.byKey(const Key('trade_plumber')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('buyJumbo')), findsOneWidget);
      expect(find.byKey(const Key('module_interactive')), findsOneWidget);
    });

    testWidgets('$name: welcome screen fits without overflow', (tester) async {
      await start(tester, size, 1.5, {});
      expect(find.byKey(const Key('google')), findsOneWidget);
      await tester.tap(find.byKey(const Key('google')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('createAccount')), findsOneWidget);
    });
  }

  testWidgets('phone keeps the bottom bar', (tester) async {
    await start(tester, const Size(392, 850), 2.75);
    expect(find.byType(InkNavBar), findsOneWidget);
    expect(find.byType(InkSideNav), findsNothing);
  });

  testWidgets('instructor saves a YouTube video in the library', (
    tester,
  ) async {
    final state = await start(tester, const Size(1366, 768), 1.5);
    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('addVideo')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('videoTitle')), 'PVC joint');
    await tester.enterText(find.byKey(const Key('videoLink')), 'not a link');
    await tester.tap(find.byKey(const Key('saveVideo')));
    await tester.pump();
    expect(find.textContaining('Paste a YouTube link'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('videoLink')),
      'https://youtu.be/dofkBeAArjA',
    );
    await tester.tap(find.byKey(const Key('saveVideo')));
    await tester.pumpAndSettle();
    expect(state.videos.single.youtubeId, 'dofkBeAArjA');
    expect(find.text('PVC joint'), findsOneWidget);
  });

  group('timestamps', () {
    test('reads YouTube-style chapter lines and skips the rest', () {
      final c = parseChapters(
        'Tools we need\n0:00 Intro\n2:15 - Cutting the pipe\n'
        '1:02:05 Testing\n(10:30) Threading',
      );
      expect([for (final x in c) x.seconds], [0, 135, 630, 3725]);
      expect(c[1].label, 'Cutting the pipe');
      expect(c[2].label, 'Threading');
      expect(clock(3725), '1:02:05');
      expect(clock(75), '1:15');
      expect(currentChapter(c, 200), 1);
      expect(currentChapter(c, 0), 0);
    });
  });

  testWidgets('video continues where it was left, timestamps jump', (
    tester,
  ) async {
    VideoScreen.usePlayer = false;
    addTearDown(() => VideoScreen.usePlayer = true);
    final state = await start(tester, const Size(1366, 768), 1.5, {
      ...signedIn,
      'video_positions': '{"dofkBeAArjA":200}',
    });
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    nav.push(
      MaterialPageRoute<void>(
        builder: (_) => const VideoScreen(
          video: VideoLink(
            title: 'PVC joint',
            youtubeId: 'dofkBeAArjA',
            chapters: '0:00 Intro\n2:15 Cutting\n5:00 Joining',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Continuing from 3:20'), findsOneWidget);
    await tester.tap(find.byKey(const Key('chapter_300')));
    await tester.pumpAndSettle();
    expect(state.positionOf('dofkBeAArjA'), 300);

    await tester.tap(find.byKey(const Key('addMark')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('markLabel')), 'Leak test');
    await tester.tap(find.byKey(const Key('saveMark')));
    await tester.pumpAndSettle();
    expect(state.marksOf('dofkBeAArjA').single.seconds, 300);
    expect(find.text('Leak test'), findsOneWidget);

    await tester.tap(find.byKey(const Key('startOver')));
    await tester.pumpAndSettle();
    nav.pop();
    await tester.pumpAndSettle();
    expect(state.positionOf('dofkBeAArjA'), 0);

    final again = AppState();
    await again.load();
    expect(again.marksOf('dofkBeAArjA').single.label, 'Leak test');
  });
}
