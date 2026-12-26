import 'dart:convert';

import 'package:http/http.dart' as http;

import 'identity.dart' show LoginEnded;

/// One online record and the version it is at.
class CloudDoc {
  const CloudDoc(this.path, this.data, this.version);
  final String path;
  final Map<String, dynamic> data;
  final String version;

  String get id => path.split('/').last;
}

/// One change. Several are saved together or not at all.
class CloudWrite {
  /// Creates or replaces [path]. With [ifVersion], only if the record is
  /// still at that version; '' means only if it does not exist yet.
  const CloudWrite.set(
    this.path,
    Map<String, Object?> this.data, {
    this.ifVersion,
  }) : merge = false;

  /// Changes only the fields in [data] of a record that must exist.
  const CloudWrite.update(this.path, Map<String, Object?> this.data)
    : merge = true,
      ifVersion = null;

  const CloudWrite.delete(this.path)
    : data = null,
      merge = false,
      ifVersion = null;

  final String path;
  final Map<String, Object?>? data;
  final bool merge;
  final String? ifVersion;
}

/// The record was changed or created by someone else in the meantime, or a
/// record to update is gone.
class CloudConflict implements Exception {
  const CloudConflict([this.message = '']);
  final String message;
  @override
  String toString() => 'CloudConflict: $message';
}

/// Where accounts, classes and registers are kept online.
abstract class CloudStore {
  /// Null when there is no such record.
  Future<CloudDoc?> get(String path);

  /// Every record directly under [collection].
  Future<List<CloudDoc>> list(String collection);

  /// Saves [writes] together. Gives each one's new version, in order.
  Future<List<String>> commit(List<CloudWrite> writes);
}

/// Firestore over its web address. The Flutter package would add several MB
/// to the app.
class FirestoreStore implements CloudStore {
  FirestoreStore({
    required this.projectId,
    required this.token,
    http.Client? client,
    Uri? host,
  }) : _client = client ?? http.Client(),
       _host = host ?? Uri.https('firestore.googleapis.com');

  final String projectId;

  /// Gives the signed-in user's token.
  final Future<String> Function() token;
  final http.Client _client;
  final Uri _host;

  static const _timeout = Duration(seconds: 30);

  String get _root => 'projects/$projectId/databases/(default)/documents';

  Uri _uri(String rest, [Map<String, String>? query]) =>
      _host.replace(path: '/v1/$_root$rest', queryParameters: query);

  Future<Map<String, String>> _headers() async => {
    'Authorization': 'Bearer ${await token()}',
    'Content-Type': 'application/json',
  };

  static Never _fail(http.Response r, String what) {
    if (r.statusCode == 401) throw const LoginEnded();
    // 409 already exists or changed; 404 / FAILED_PRECONDITION: gone.
    if (r.statusCode == 409 ||
        r.statusCode == 404 ||
        r.body.contains('FAILED_PRECONDITION')) {
      throw CloudConflict(what);
    }
    throw http.ClientException('$what: HTTP ${r.statusCode}');
  }

  @override
  Future<CloudDoc?> get(String path) async {
    final r = await _client
        .get(_uri('/$path'), headers: await _headers())
        .timeout(_timeout);
    if (r.statusCode == 404) return null;
    if (r.statusCode != 200) _fail(r, path);
    return _doc(jsonDecode(utf8.decode(r.bodyBytes)) as Map);
  }

  @override
  Future<List<CloudDoc>> list(String collection) async {
    final out = <CloudDoc>[];
    var page = '';
    do {
      final r = await _client
          .get(
            _uri('/$collection', {
              'pageSize': '100',
              if (page.isNotEmpty) 'pageToken': page,
            }),
            headers: await _headers(),
          )
          .timeout(_timeout);
      if (r.statusCode != 200) _fail(r, collection);
      final j = jsonDecode(utf8.decode(r.bodyBytes)) as Map;
      for (final d in (j['documents'] ?? const []) as List) {
        out.add(_doc(d as Map));
      }
      page = (j['nextPageToken'] ?? '') as String;
    } while (page.isNotEmpty);
    return out;
  }

  @override
  Future<List<String>> commit(List<CloudWrite> writes) async {
    if (writes.isEmpty) return const [];
    final r = await _client
        .post(
          _uri(':commit'),
          headers: await _headers(),
          body: jsonEncode({
            'writes': [for (final w in writes) _write(w)],
          }),
        )
        .timeout(_timeout);
    if (r.statusCode != 200) _fail(r, writes.first.path);
    final j = jsonDecode(r.body) as Map;
    return [
      for (final w in (j['writeResults'] ?? const []) as List)
        ((w as Map)['updateTime'] ?? '') as String,
    ];
  }

  Map<String, Object?> _write(CloudWrite w) {
    final name = '$_root/${w.path}';
    if (w.data == null) return {'delete': name};
    return {
      'update': {'name': name, 'fields': _fields(w.data!)},
      if (w.merge) 'updateMask': {'fieldPaths': w.data!.keys.toList()},
      if (w.merge)
        'currentDocument': {'exists': true}
      else if (w.ifVersion != null)
        'currentDocument': w.ifVersion!.isEmpty
            ? {'exists': false}
            : {'updateTime': w.ifVersion},
    };
  }

  CloudDoc _doc(Map j) => CloudDoc(
    (j['name'] as String).substring(_root.length + 1),
    _plain((j['fields'] ?? const {}) as Map),
    (j['updateTime'] ?? '') as String,
  );

  static Map<String, Object?> _fields(Map m) => {
    for (final e in m.entries) e.key as String: _value(e.value),
  };

  static Map<String, Object?> _value(Object? v) => switch (v) {
    null => {'nullValue': null},
    final bool b => {'booleanValue': b},
    final int i => {'integerValue': '$i'},
    final double d => {'doubleValue': d},
    final String s => {'stringValue': s},
    final List l => {
      'arrayValue': {
        'values': [for (final x in l) _value(x)],
      },
    },
    final Map m => {
      'mapValue': {'fields': _fields(m)},
    },
    _ => throw ArgumentError('Cannot store $v'),
  };

  static Map<String, dynamic> _plain(Map f) => {
    for (final e in f.entries) e.key as String: _unwrap(e.value as Map),
  };

  static Object? _unwrap(Map v) {
    final MapEntry(:key, :value) = v.entries.first;
    return switch (key) {
      'integerValue' => int.parse(value as String),
      'arrayValue' => [
        for (final x in ((value as Map)['values'] ?? const []) as List)
          _unwrap(x as Map),
      ],
      'mapValue' => _plain(((value as Map)['fields'] ?? const {}) as Map),
      _ => value,
    };
  }
}

/// Keeps the online records in memory: for tests and the browser preview.
class MemoryStore implements CloudStore {
  final _docs = <String, CloudDoc>{};
  var _n = 0;

  /// Set to act as if there is no internet.
  bool offline = false;

  /// Set to act as if the Google login has ended.
  bool loggedOut = false;

  /// Every path stored, for tests.
  Iterable<String> get paths => _docs.keys;

  void _check() {
    if (offline) throw http.ClientException('No internet');
    if (loggedOut) throw const LoginEnded();
  }

  static Map<String, dynamic> _copy(Map m) =>
      jsonDecode(jsonEncode(m)) as Map<String, dynamic>;

  @override
  Future<CloudDoc?> get(String path) async {
    _check();
    final d = _docs[path];
    return d == null ? null : CloudDoc(path, _copy(d.data), d.version);
  }

  @override
  Future<List<CloudDoc>> list(String collection) async {
    _check();
    return [
      for (final d in _docs.values.toList())
        if (d.path.startsWith('$collection/') &&
            !d.path.substring(collection.length + 1).contains('/'))
          CloudDoc(d.path, _copy(d.data), d.version),
    ];
  }

  @override
  Future<List<String>> commit(List<CloudWrite> writes) async {
    _check();
    for (final w in writes) {
      final now = _docs[w.path];
      if (w.merge && now == null) throw CloudConflict(w.path);
      if (w.ifVersion != null && w.ifVersion != (now?.version ?? '')) {
        throw CloudConflict(w.path);
      }
    }
    return [
      for (final w in writes)
        () {
          if (w.data == null) {
            _docs.remove(w.path);
            return '';
          }
          final v = '${++_n}';
          _docs[w.path] = CloudDoc(w.path, {
            if (w.merge) ..._docs[w.path]!.data,
            ..._copy(w.data!),
          }, v);
          return v;
        }(),
    ];
  }
}
