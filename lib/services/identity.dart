import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../firebase_options.dart';
import 'firebase.dart';

/// Who a Google login belongs to.
class SignedIn {
  const SignedIn({required this.uid, required this.email, this.name = ''});
  final String uid;
  final String email;

  /// The name on the Google account, to fill in the sign-up form.
  final String name;
}

/// The Google login has ended: the person has to log in again.
class LoginEnded implements Exception {
  const LoginEnded();
  @override
  String toString() => 'LoginEnded';
}

/// The login itself, separate from the profile kept online.
abstract class Identity {
  /// Lets the person choose an account. Null if they went back.
  Future<SignedIn?> signIn();
  Future<void> signOut();

  /// The signed-in account's token for the online store. Throws [LoginEnded]
  /// when there is none any more.
  Future<String> token();

  /// Asks for a fresh login if Google needs one before [delete]. False if the
  /// person went back or chose another account.
  Future<bool> confirm();

  /// Deletes the login. Call [confirm] first.
  Future<void> delete();
}

class GoogleIdentity implements Identity {
  static Future<void>? _ready;

  @override
  Future<SignedIn?> signIn() async {
    await firebaseUser();
    final auth = FirebaseAuth.instance;
    final UserCredential c;
    if (kIsWeb) {
      try {
        c = await auth.signInWithPopup(
          GoogleAuthProvider()
            ..setCustomParameters({'prompt': 'select_account'}),
        );
      } on FirebaseAuthException catch (e) {
        if (e.code == 'popup-closed-by-user' ||
            e.code == 'cancelled-popup-request') {
          return null;
        }
        rethrow;
      }
    } else {
      await (_ready ??= GoogleSignIn.instance.initialize(
        serverClientId: DefaultFirebaseOptions.googleClientId,
      ));
      final GoogleSignInAccount account;
      try {
        account = await GoogleSignIn.instance.authenticate();
      } on GoogleSignInException catch (e) {
        if (e.code == GoogleSignInExceptionCode.canceled) return null;
        rethrow;
      }
      c = await auth.signInWithCredential(
        GoogleAuthProvider.credential(idToken: account.authentication.idToken),
      );
    }
    final u = c.user!;
    return SignedIn(
      uid: u.uid,
      email: u.email ?? '',
      name: u.displayName ?? '',
    );
  }

  @override
  Future<void> signOut() async {
    if (await firebaseUser() == null) return;
    await FirebaseAuth.instance.signOut();
    if (!kIsWeb && _ready != null) await GoogleSignIn.instance.signOut();
  }

  @override
  Future<String> token() async {
    final u = await firebaseUser();
    if (u == null || u.isAnonymous) throw const LoginEnded();
    try {
      return (await u.getIdToken())!;
    } on FirebaseAuthException catch (e) {
      if (const {
        'user-token-expired',
        'user-disabled',
        'user-not-found',
        'invalid-user-token',
        'invalid-credential',
        'no-current-user',
      }.contains(e.code)) {
        throw const LoginEnded();
      }
      rethrow;
    }
  }

  @override
  Future<bool> confirm() async {
    final u = await firebaseUser();
    if (u == null) return false;
    // Google accepts a login of the last 5 minutes; ask a little before.
    final last = u.metadata.lastSignInTime;
    if (last != null &&
        DateTime.now().difference(last) < const Duration(minutes: 3)) {
      return true;
    }
    return (await signIn())?.uid == u.uid;
  }

  @override
  Future<void> delete() async {
    final u = await firebaseUser();
    if (u == null) return;
    try {
      await u.delete();
    } on FirebaseAuthException catch (e) {
      // Google asks for a fresh login before deleting an old session.
      if (e.code != 'requires-recent-login') rethrow;
      final again = await signIn();
      if (again == null || again.uid != u.uid) rethrow;
      await FirebaseAuth.instance.currentUser!.delete();
    }
  }
}

/// Logs in without Google, for tests and the browser preview.
class PreviewIdentity implements Identity {
  PreviewIdentity([
    this.who = const SignedIn(uid: 'preview', email: 'preview@gmail.com'),
  ]);

  /// The account the next [signIn] gives; null acts like going back.
  SignedIn? who;

  @override
  Future<SignedIn?> signIn() async => who;
  @override
  Future<void> signOut() async {}
  @override
  Future<String> token() async => '';
  @override
  Future<bool> confirm() async => who != null;
  @override
  Future<void> delete() async {}
}
