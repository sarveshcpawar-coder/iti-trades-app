import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iti_trades/main.dart';
import 'package:iti_trades/models/video_manifest.dart';
import 'package:iti_trades/models/videos.dart';
import 'package:iti_trades/screens/video_screen.dart';
import 'package:iti_trades/state/app_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const videos = '''
{"library":1,"videos":[
 {"trade":"plumber","years":[1],"folder":"1.2 Hand Tools","title":"Marking","id":"v1"},
 {"trade":"plumber","years":[1],"folder":"1.10 Pumps","title":"Pump types","id":"v2"}]}''';

Future<AppState> start(
  WidgetTester tester, {
  String role = 'instructor',
}) async {
  tester.view.physicalSize = const Size(360, 740) * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  VideoScreen.usePlayer = false;
  addTearDown(() {
    VideoScreen.usePlayer = true;
    manifestVideos.clear();
  });
  applyVideoManifest(videos);
  SharedPreferences.setMockInitialValues({
    'user_name': 'Ravi Patil',
    'user_phone': '9876543210',
    'user_role': role,
    'preview_purchases': ['plumber_jumbo_y1'],
  });
  final state = AppState();
  await state.load();
  await tester.pumpWidget(KaushalyaApp(state: state));
  await tester.pumpAndSettle();
  return state;
}

Future<void> tap(WidgetTester tester, String key) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('library shows one videos folder, then modules, then videos', (
    tester,
  ) async {
    final app = await start(tester);
    app.showTab(2);
    await tester.pumpAndSettle();
    expect(find.text('Marking'), findsNothing);
    expect(find.text('Pump types'), findsNothing);
    await tester.drag(find.text('Lessons'), const Offset(-300, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Videos'));
    await tester.pumpAndSettle();
    expect(find.text('Marking'), findsNothing);
    await tap(tester, 'libraryVideos_plumber');
    expect(find.text('1.2 Hand Tools'), findsOneWidget);
    expect(find.text('1.10 Pumps'), findsOneWidget);
    expect(find.text('Marking'), findsNothing);
    await tap(tester, 'folder_1.2 Hand Tools');
    expect(find.text('Marking'), findsOneWidget);
    expect(find.text('Pump types'), findsNothing);
  });

  for (final (role, tab) in [('instructor', 3), ('trainee', 4)]) {
    testWidgets('$role: initials open My profile and Log out', (tester) async {
      final app = await start(tester, role: role);
      await tap(tester, 'accountMenu');
      await tap(tester, 'menuProfile');
      expect(app.homeTab, tab);
      expect(find.text('Profile'), findsWidgets);
      app.showTab(0);
      await tester.pumpAndSettle();
      await tap(tester, 'accountMenu');
      await tap(tester, 'menuLogOut');
      expect(app.user, isNull);
      expect(find.byKey(const Key('login')), findsOneWidget);
    });
  }

  testWidgets('every trainee module is ₹49', (tester) async {
    final app = await start(tester, role: 'trainee');
    expect(find.text('₹49'), findsNWidgets(4));
    expect(find.textContaining('Free while'), findsOneWidget);
    for (final t in [1, 2]) {
      app.showTab(t);
      await tester.pumpAndSettle();
      expect(find.text('₹49'), findsOneWidget);
      expect(find.text('Free'), findsNothing);
    }
  });

  testWidgets('full screen turns the phone, fills it, and back leaves it', (
    tester,
  ) async {
    final calls = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (c) async {
        if (c.method.startsWith('SystemChrome.setPreferred') ||
            c.method.startsWith('SystemChrome.setEnabledSystemUIMode')) {
          calls.add('${c.arguments}');
        }
        return null;
      },
    );
    await start(tester);
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    nav.push(
      MaterialPageRoute<void>(
        builder: (_) => const VideoScreen(
          video: VideoLink(title: 'Marking', youtubeId: 'v1', bunny: true),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tap(tester, 'fullscreen');
    expect(calls.join(), contains('landscapeLeft'));
    expect(calls.join(), contains('immersiveSticky'));
    tester.view.physicalSize = const Size(740, 360) * 2;
    await tester.pumpAndSettle();
    expect(find.text('TIMESTAMPS'), findsNothing);
    expect(
      tester.getSize(find.byKey(const Key('playerStandIn'))),
      const Size(640, 360),
    );

    calls.clear();
    await tester.binding.handlePopRoute();
    tester.view.physicalSize = const Size(360, 740) * 2;
    await tester.pumpAndSettle();
    expect(find.text('TIMESTAMPS'), findsOneWidget);
    expect(calls, [
      '[DeviceOrientation.portraitUp]',
      'SystemUiMode.edgeToEdge',
    ]);

    await tap(tester, 'fullscreen');
    await tap(tester, 'exitFullscreen');
    expect(find.text('TIMESTAMPS'), findsOneWidget);
  });
}
