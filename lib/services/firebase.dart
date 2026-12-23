import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../firebase_options.dart';

Future<User?>? _restored;

/// Connects to Firebase once and gives who is signed in on this device, if
/// anyone. Waits until a saved sign-in is read back, which takes a moment in
/// a browser: asking too early would look like nobody is signed in.
Future<User?> firebaseUser() async {
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }
  await (_restored ??= FirebaseAuth.instance.authStateChanges().first);
  return FirebaseAuth.instance.currentUser;
}
