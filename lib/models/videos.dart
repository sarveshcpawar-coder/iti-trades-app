/// A video the instructor saved to show in class (a YouTube link).
class VideoLink {
  const VideoLink({
    required this.title,
    required this.youtubeId,
    this.chapters = '',
    this.bunny = false,
  });
  final String title;

  /// The YouTube id, or the Bunny Stream video id when [bunny] is true.
  final String youtubeId;
  final bool bunny;

  /// Timestamps, one per line, like "2:15 Cutting the pipe".
  final String chapters;

  Map<String, String> toJson() => {
    't': title,
    'y': youtubeId,
    if (chapters.isNotEmpty) 'c': chapters,
  };

  static VideoLink? fromJson(Object? j) {
    if (j is! Map) return null;
    final t = j['t'], y = j['y'], c = j['c'];
    if (t is! String || y is! String || !_id.hasMatch(y)) return null;
    return VideoLink(title: t, youtubeId: y, chapters: c is String ? c : '');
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

/// One point in a video that can be jumped to.
class Chapter {
  const Chapter(this.seconds, this.label, {this.mine = false});
  final int seconds;
  final String label;

  /// True for a timestamp the instructor added while watching.
  final bool mine;

  Map<String, Object> toJson() => {'s': seconds, 'l': label};

  static Chapter? fromJson(Object? j) {
    if (j is! Map) return null;
    final s = j['s'], l = j['l'];
    if (s is! int || l is! String) return null;
    return Chapter(s, l, mine: true);
  }

  @override
  bool operator ==(Object other) =>
      other is Chapter &&
      other.seconds == seconds &&
      other.label == label &&
      other.mine == mine;
  @override
  int get hashCode => Object.hash(seconds, label, mine);
}

final _stamp = RegExp(
  r'^[\s\-\u2022*(\[]*((?:\d{1,2}:)?\d{1,2}:\d{2})[)\]]?\s*[-\u2013:|.]?\s*(.*)$',
);

/// Reads timestamps written one per line, as in a YouTube description:
/// "0:00 Intro", "12:05 - Threading", "1:02:30 Testing". Other lines are
/// skipped. Sorted by time.
List<Chapter> parseChapters(String text) {
  final out = <Chapter>[];
  for (final line in text.split('\n')) {
    final m = _stamp.firstMatch(line.trim());
    if (m == null) continue;
    final parts = m[1]!.split(':').map(int.parse).toList();
    var secs = 0;
    for (final p in parts) {
      secs = secs * 60 + p;
    }
    final label = m[2]!.trim();
    out.add(Chapter(secs, label.isEmpty ? clock(secs) : label));
  }
  out.sort((a, b) => a.seconds.compareTo(b.seconds));
  return out;
}

/// 75 → "1:15", 3725 → "1:02:05".
String clock(int seconds) {
  final h = seconds ~/ 3600, m = seconds % 3600 ~/ 60, s = seconds % 60;
  final ss = s.toString().padLeft(2, '0');
  return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$ss' : '$m:$ss';
}

/// The chapter playing at [position]: the last one that started at or
/// before it. -1 before the first.
int currentChapter(List<Chapter> chapters, int position) {
  var i = -1;
  for (var k = 0; k < chapters.length; k++) {
    if (chapters[k].seconds <= position) i = k;
  }
  return i;
}
