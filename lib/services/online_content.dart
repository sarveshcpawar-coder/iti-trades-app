import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' show sha1;
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';

import 'doc_cache.dart';
import 'fetch_text.dart';

/// One file of online/index.json.
class OnlineFile {
  const OnlineFile({
    required this.file,
    required this.sha,
    this.shown = 0,
    this.years = const {},
  });
  final String file;

  /// SHA-1 of the file, to know a changed or broken copy.
  final String sha;

  /// Question files only: how many questions, and of which years.
  final int shown;
  final Set<int> years;
}

/// The lessons, labs and question files. They are kept online so that the app
/// stays small and a correction needs no app update. Each is downloaded when
/// it is first needed, then read from the phone, also without internet.
///
/// `tool/build_online.py` makes the files and explains them.
class OnlineContent {
  OnlineContent({Future<String?> Function(String url)? fetch, DocCache? cache})
    : _fetch = fetch ?? fetchText,
      _cache = cache ?? DocCache(name: 'online');

  final Future<String?> Function(String url) _fetch;
  final DocCache _cache;

  /// The commit this app was built from. Its files stay reachable when the
  /// main branch has newer ones or, in a test build, none yet.
  static const _built = String.fromEnvironment(
    'CONTENT_REF',
    defaultValue: 'main',
  );
  static const _repo = 'sarveshcpawar-coder/iti-trades-app';

  static String _raw(String ref, String file) =>
      'https://raw.githubusercontent.com/$_repo/$ref/online/$file';

  /// The second address is a public copy of the same repository, for when
  /// GitHub is busy.
  static List<String> _places(String file) => [
    _raw('main', file),
    if (_built != 'main') _raw(_built, file),
    'https://cdn.jsdelivr.net/gh/$_repo@$_built/online/$file',
  ];

  Map<String, OnlineFile> files = {};
  int _serial = -1;

  /// The newest build on Google Play, 0 if not known.
  int latestBuild = 0;

  static const _key = 'online_index';

  bool _apply(String text) {
    try {
      final j = jsonDecode(text) as Map;
      final serial = j['serial'] as int;
      if (j['format'] != 1 || serial < _serial) return false;
      final all = {
        for (final MapEntry(:key, value: v) in (j['files'] as Map).entries)
          key as String: OnlineFile(
            file: (v as Map)['file'] as String,
            sha: v['sha1'] as String,
            shown: (v['shown'] as int?) ?? 0,
            years: ((v['years'] as List?) ?? const []).cast<int>().toSet(),
          ),
      };
      files = all;
      _serial = serial;
      latestBuild = (j['latest_build'] as int?) ?? 0;
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Reads the list that came with the app, or the last one downloaded.
  Future<void> open() async {
    try {
      _apply(await rootBundle.loadString('online/index.json'));
    } catch (_) {}
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(_key) case final kept?) _apply(kept);
  }

  /// Gets the newest list. Gives true if there was one.
  Future<bool> refresh() async {
    final text = await _fetch(_raw('main', 'index.json'));
    if (text == null || !_apply(text)) return false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, text);
    return true;
  }

  final _loading = <String, Future<String?>>{};

  /// The text of [name], or null when it is not on the phone and could not be
  /// downloaded. Without internet an older copy is used.
  Future<String?> load(String name) =>
      _loading[name] ??= _load(name).whenComplete(() {
        // Not returned: whenComplete would wait for it, which is this one.
        _loading.remove(name);
      });

  Future<String?> _load(String name) async {
    final f = files[name];
    if (f == null) return null;
    Uint8List? kept;
    try {
      kept = await _cache.read(f.file);
    } catch (_) {}
    if (kept != null && '${sha1.convert(kept)}' == f.sha) {
      return utf8.decode(kept);
    }
    for (final url in _places(f.file)) {
      final text = await _fetch(url);
      if (text == null) continue;
      final bytes = utf8.encode(text);
      if ('${sha1.convert(bytes)}' != f.sha) continue;
      try {
        await _cache.write(f.file, bytes);
      } catch (_) {
        // Phone storage full: still show it this time.
      }
      return text;
    }
    // A copy is only ever saved whole, so an older one is safe to use.
    return kept == null ? null : utf8.decode(kept);
  }

  /// Removes every downloaded file from this phone.
  Future<void> clear() => _cache.clear();
}
