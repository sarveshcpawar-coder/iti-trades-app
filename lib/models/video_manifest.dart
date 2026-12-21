import 'dart:convert';

import 'content.dart';

/// Where the video list lives. Editing videos.json on the main branch of the
/// GitHub repository changes the videos in every app within a few minutes,
/// without a new APK.
const videoManifestUrl =
    'https://raw.githubusercontent.com/sarveshcpawar-coder/iti-trades-app/main/videos.json';

/// Bunny Stream library the video ids belong to (not a secret).
int bunnyLibrary = 844025;

/// Bunny videos by trade id, from the manifest.
final Map<String, List<ContentItem>> manifestVideos = {};

/// Reads the manifest text. Returns false, and keeps the old list, if it is
/// not valid.
bool applyVideoManifest(String text) {
  try {
    final j = jsonDecode(text) as Map;
    final lib = j['library'];
    final out = <String, List<ContentItem>>{};
    for (final v in j['videos'] as List) {
      if (v is! Map) continue;
      final trade = v['trade'], title = v['title'], id = v['id'];
      if (trade is! String || title is! String || id is! String) continue;
      if (id.trim().isEmpty) continue;
      final years = v['years'] is List
          ? (v['years'] as List).whereType<int>().toSet()
          : {1};
      final ch = v['chapters'];
      out
          .putIfAbsent(trade, () => [])
          .add(
            ContentItem(
              title: title,
              subtitle: v['subtitle'] is String ? v['subtitle'] as String : '',
              asset: 'bunny:${id.trim()}',
              years: years.isEmpty ? {1} : years,
              folder: v['folder'] is String
                  ? (v['folder'] as String).trim()
                  : '',
              chapters: ch is List
                  ? ch.whereType<String>().join('\n')
                  : ch is String
                  ? ch
                  : '',
            ),
          );
    }
    if (lib is int) bunnyLibrary = lib;
    manifestVideos
      ..clear()
      ..addAll(out);
    return true;
  } catch (_) {
    return false;
  }
}
