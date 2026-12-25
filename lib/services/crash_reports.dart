import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

import '../firebase_options.dart';

/// Tells us when the app breaks on somebody's phone: what failed, where in
/// the code, and the phone model. Never who the person is.
///
/// Only in builds made with `--dart-define=CRASH_REPORTS=true`, which today
/// is the test APK. The Play bundle must stay without it until the Data
/// safety form and the privacy policy mention crash reports.
/// AndroidManifest.xml keeps it off until [startCrashReports] turns it on.
const crashReports = bool.fromEnvironment('CRASH_REPORTS');

Future<void> startCrashReports() async {
  if (!crashReports || kIsWeb) return;
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
    final reports = FirebaseCrashlytics.instance;
    await reports.setCrashlyticsCollectionEnabled(true);
    final shown = FlutterError.onError;
    FlutterError.onError = (details) {
      shown?.call(details);
      reports.recordFlutterError(details);
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      reports.recordError(error, stack);
      return true;
    };
  } catch (_) {
    // The app must open even if this cannot start.
  }
}
