import 'dart:convert';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../firebase_options.dart';
import 'doc_cache.dart';
import 'firestore_docs.dart';

/// Downloads one PDF by its path in Firestore, e.g.
/// `docs/Plumber_Split_Up.pdf`.
typedef DocFetch = Future<Uint8List> Function(String path);

/// The PDFs. They are kept online so the app stays small: each one is
/// downloaded the first time it is opened, then read from the phone.
///
/// A file online is never replaced. A corrected PDF is uploaded under a new
/// name, because phones keep using the copy they already have.
class Documents {
  Documents({DocFetch? fetch, DocCache? cache})
    : _fetch = fetch ?? _fromFirebase,
      _cache = cache ?? DocCache();

  final DocFetch _fetch;
  final DocCache _cache;

  Future<Uint8List> load(String path) async {
    final name = path.split('/').last;
    try {
      final saved = await _cache.read(name);
      if (saved != null && _isPdf(saved)) return saved;
    } catch (_) {
      // An unreadable copy is downloaded again.
    }
    final bytes = await _fetch(path);
    if (!_isPdf(bytes)) throw FormatException('Not a PDF: $path');
    try {
      await _cache.write(name, bytes);
    } catch (_) {
      // Phone storage full: still show the PDF this time.
    }
    return bytes;
  }

  /// Removes every downloaded PDF from this phone.
  Future<void> clear() => _cache.clear();

  /// Deletes the anonymous Firebase sign-in made for downloads, so "Delete my
  /// account" also removes the app's online ID. Does nothing when the app
  /// never signed in.
  static Future<void> deleteOnlineId() async {
    if (Firebase.apps.isEmpty) return;
    await FirebaseAuth.instance.currentUser?.delete();
  }

  static bool _isPdf(Uint8List b) =>
      b.length > 5 && latin1.decode(b.sublist(0, 5)) == '%PDF-';

  static Future<Uint8List> _fromFirebase(String path) => FirestoreDocs(
    projectId: DefaultFirebaseOptions.currentPlatform.projectId,
    token: _token,
  ).fetch(path);

  static Future<String> _token() async {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
    // The database only answers a signed-in app. Until the real OTP login is
    // online, the app signs in without a name.
    final auth = FirebaseAuth.instance;
    final user = auth.currentUser ?? (await auth.signInAnonymously()).user!;
    return (await user.getIdToken())!;
  }
}
