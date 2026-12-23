import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Which Firebase project the app talks to. These values are not secret:
/// every copy of an app carries them. The database rules protect the files.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform => kIsWeb ? web : android;

  // One key for both, so restricting it to a website or to an Android app in
  // Google Cloud would break the other.
  static const _apiKey = 'AIzaSyBeiWJACfhdzGG_oxmj-k4WsdyIkLX-sho';

  /// The web login client, made when Google login was turned on. Android asks
  /// Google for a login that this Firebase project accepts.
  static const googleClientId =
      '919655799696-2n74pipit3ta6ffood1mksmkvhi260f2.apps.googleusercontent.com';

  static const android = FirebaseOptions(
    apiKey: _apiKey,
    appId: '1:919655799696:android:b05d6b61004a9221907115',
    messagingSenderId: '919655799696',
    projectId: 'kaushalya-e3e23',
    storageBucket: 'kaushalya-e3e23.firebasestorage.app',
  );

  static const web = FirebaseOptions(
    apiKey: _apiKey,
    appId: '1:919655799696:web:3586511dbe183a71907115',
    messagingSenderId: '919655799696',
    projectId: 'kaushalya-e3e23',
    authDomain: 'kaushalya-e3e23.firebaseapp.com',
    storageBucket: 'kaushalya-e3e23.firebasestorage.app',
  );
}
