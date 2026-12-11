/// A video the instructor saved to show in class (a YouTube link).
class VideoLink {
  const VideoLink({required this.title, required this.youtubeId});
  final String title;
  final String youtubeId;

  Map<String, String> toJson() => {'t': title, 'y': youtubeId};

  static VideoLink? fromJson(Object? j) {
    if (j is! Map) return null;
    final t = j['t'], y = j['y'];
    if (t is! String || y is! String || !_id.hasMatch(y)) return null;
    return VideoLink(title: t, youtubeId: y);
  }

  @override
  bool operator ==(Object other) =>
      other is VideoLink &&
      other.youtubeId == youtubeId &&
      other.title == title;
  @override
  int get hashCode => Object.hash(title, youtubeId);
}

final _id = RegExp(r'^[A-Za-z0-9_-]{11}$');

/// Reads the video id from any usual YouTube link (watch, youtu.be, shorts,
/// embed, live) or a bare 11-character id. Returns null if it is not one.
String? youtubeIdFrom(String input) {
  final s = input.trim();
  if (_id.hasMatch(s)) return s;
  final uri = Uri.tryParse(s.contains('://') ? s : 'https://$s');
  if (uri == null) return null;
  final host = uri.host
      .toLowerCase()
      .replaceFirst('www.', '')
      .replaceFirst('m.', '');
  String? id;
  if (host == 'youtu.be') {
    id = uri.pathSegments.isEmpty ? null : uri.pathSegments.first;
  } else if (host == 'youtube.com' ||
      host == 'music.youtube.com' ||
      host == 'youtube-nocookie.com') {
    final seg = uri.pathSegments;
    if (seg.isNotEmpty && seg.first == 'watch') {
      id = uri.queryParameters['v'];
    } else if (seg.length >= 2 &&
        const {'shorts', 'embed', 'live', 'v'}.contains(seg.first)) {
      id = seg[1];
    }
  }
  return id != null && _id.hasMatch(id) ? id : null;
}
