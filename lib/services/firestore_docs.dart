import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

/// Reads one PDF from Firestore. It is kept as `docs/<name>` with the number
/// of parts, and the bytes in `docs/<name>/parts/<n>`, because a Firestore
/// document holds at most 1 MiB. `tool/upload_docs.py` writes this layout.
///
/// Uses Firestore's web address and not its Flutter package, which would add
/// several MB to the app for this one job.
class FirestoreDocs {
  FirestoreDocs({
    required this.projectId,
    required this.token,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String projectId;

  /// Gives the signed-in user's token.
  final Future<String> Function() token;
  final http.Client _client;

  Future<Uint8List> fetch(String path) async {
    final auth = await token();
    final info = await _get(path, auth);
    final size = int.parse(info['size']!['integerValue'] as String);
    final parts = int.parse(info['parts']!['integerValue'] as String);
    final chunks = await Future.wait([
      for (var i = 0; i < parts; i++)
        _get(
          '$path/parts/$i',
          auth,
        ).then((f) => base64Decode(f['b']!['bytesValue'] as String)),
    ]);
    final out = BytesBuilder(copy: false);
    chunks.forEach(out.add);
    if (out.length != size) {
      throw FormatException('$path: ${out.length} of $size bytes');
    }
    return out.takeBytes();
  }

  Future<Map<String, Map<String, dynamic>>> _get(
    String path,
    String auth,
  ) async {
    final res = await _client
        .get(
          Uri.https(
            'firestore.googleapis.com',
            '/v1/projects/$projectId/databases/(default)/documents/$path',
          ),
          headers: {'Authorization': 'Bearer $auth'},
        )
        .timeout(const Duration(seconds: 90));
    if (res.statusCode != 200) {
      throw http.ClientException('$path: HTTP ${res.statusCode}');
    }
    final fields = (jsonDecode(res.body) as Map)['fields'] as Map;
    return fields.map((k, v) => MapEntry(k as String, (v as Map).cast()));
  }
}
