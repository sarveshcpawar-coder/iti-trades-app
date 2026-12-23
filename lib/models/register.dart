/// Attendance register and daily diary for one batch, kept free of Flutter
/// so the rules can be tested. Rules follow Sarvesh's Excel register:
/// - Sundays and the 2nd and 4th Saturday are off; festivals are typed in.
/// - Working days = days present + days absent; % = present ÷ working × 100.
/// - Months carry forward; H1 and H2 have dates the instructor sets.
/// - Total % = average of H1 % and H2 %. 80% is needed in each half.
/// - The instructor's own OD / CL / EL / ML / Comp off is only a note: the
///   trainees' attendance is still marked that day.
library;

const minPercent = 80.0;

enum DayKind { working, holiday, off }

/// What the instructor did on a day. Only [present] moves the split-up on.
enum InstructorStatus { present, od, cl, el, ml, compOff, workedHoliday }

extension InstructorStatusInfo on InstructorStatus {
  String get code => switch (this) {
    InstructorStatus.present => '',
    InstructorStatus.od => 'OD',
    InstructorStatus.cl => 'CL',
    InstructorStatus.el => 'EL',
    InstructorStatus.ml => 'ML',
    InstructorStatus.compOff => 'Comp off',
    InstructorStatus.workedHoliday => 'Worked',
  };

  String get title => switch (this) {
    InstructorStatus.present => 'Present',
    InstructorStatus.od => 'OD (outside duty)',
    InstructorStatus.cl => 'CL',
    InstructorStatus.el => 'EL',
    InstructorStatus.ml => 'ML',
    InstructorStatus.compOff => 'Comp off',
    InstructorStatus.workedHoliday => 'Worked on holiday',
  };

  /// Away from class: trainees do self study.
  bool get away =>
      this != InstructorStatus.present &&
      this != InstructorStatus.workedHoliday;
}

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

String isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

DateTime parseIso(String s) {
  final p = s.split('-').map(int.parse).toList();
  return DateTime(p[0], p[1], p[2]);
}

/// Sunday, or 2nd / 4th Saturday: the label shown in the register.
String? defaultOffLabel(DateTime d) {
  if (d.weekday == DateTime.sunday) return 'रविवार';
  if (d.weekday == DateTime.saturday) {
    if (d.day >= 8 && d.day <= 14) return 'दुसरा शनिवार';
    if (d.day >= 22 && d.day <= 28) return 'चौथा शनिवार';
  }
  return null;
}

class Trainee {
  const Trainee({
    required this.id,
    required this.name,
    this.uid = '',
    this.from,
  });
  final String id;
  final String name;

  /// The trainee's app account once linked; '' if not.
  final String uid;

  /// First day in the batch, for one who joined after attendance began. Days
  /// before it do not count for them. Null: from the start.
  final DateTime? from;

  bool get linked => uid.isNotEmpty;

  Trainee withUid(String u) => Trainee(id: id, name: name, uid: u, from: from);
  Trainee withName(String n) => Trainee(id: id, name: n, uid: uid, from: from);
  Trainee withFrom(DateTime d) =>
      Trainee(id: id, name: name, uid: uid, from: d);

  Map<String, Object> toJson() => {
    'id': id,
    'n': name,
    if (uid.isNotEmpty) 'u': uid,
    if (from != null) 'f': isoDate(from!),
  };
  static Trainee fromJson(Map j) => Trainee(
    id: j['id'] as String,
    name: j['n'] as String,
    uid: (j['u'] ?? '') as String,
    from: j['f'] == null ? null : parseIso(j['f'] as String),
  );
}

/// How alike two names are, 0 to 1: the share of letter pairs in common.
double nameLikeness(String a, String b) {
  List<String> pairs(String s) {
    final t = s.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
    return [for (var i = 0; i + 1 < t.length; i++) t.substring(i, i + 2)];
  }

  final x = pairs(a), y = pairs(b);
  if (x.isEmpty || y.isEmpty) return 0;
  final total = x.length + y.length;
  var both = 0;
  for (final p in x) {
    if (y.remove(p)) both++;
  }
  return 2 * both / total;
}

/// Everything recorded for one date.
class DayRecord {
  DayKind? kind; // null: the default (off on Sundays etc., else working)
  String holiday = ''; // name of the holiday, e.g. दिवाळी
  InstructorStatus status = InstructorStatus.present;
  bool marked = false; // attendance taken
  Set<String> absent = {};
  String otherWork = ''; // diary: other work done
  String theory = ''; // diary: lesson changed by hand ('' = from split-up)
  String practical = '';

  bool get isEmpty =>
      kind == null &&
      holiday.isEmpty &&
      status == InstructorStatus.present &&
      !marked &&
      absent.isEmpty &&
      otherWork.isEmpty &&
      theory.isEmpty &&
      practical.isEmpty;

  Map<String, Object> toJson() => {
    if (kind != null) 'k': kind!.name,
    if (holiday.isNotEmpty) 'h': holiday,
    if (status != InstructorStatus.present) 's': status.name,
    if (marked) 'm': 1,
    if (absent.isNotEmpty) 'a': absent.toList(),
    if (otherWork.isNotEmpty) 'o': otherWork,
    if (theory.isNotEmpty) 'th': theory,
    if (practical.isNotEmpty) 'pr': practical,
  };

  static DayRecord fromJson(Map j) => DayRecord()
    ..kind = j['k'] == null ? null : DayKind.values.byName(j['k'] as String)
    ..holiday = (j['h'] as String?) ?? ''
    ..status = j['s'] == null
        ? InstructorStatus.present
        : InstructorStatus.values.byName(j['s'] as String)
    ..marked = j['m'] == 1
    ..absent = {...((j['a'] as List?) ?? const []).cast<String>()}
    ..otherWork = (j['o'] as String?) ?? ''
    ..theory = (j['th'] as String?) ?? ''
    ..practical = (j['pr'] as String?) ?? '';
}

class DateSpan {
  const DateSpan(this.from, this.to);
  final DateTime from;
  final DateTime to;
  bool contains(DateTime d) => !d.isBefore(from) && !d.isAfter(to);
  Map<String, String> toJson() => {'f': isoDate(from), 't': isoDate(to)};
  static DateSpan? fromJson(Object? j) => j is Map
      ? DateSpan(parseIso(j['f'] as String), parseIso(j['t'] as String))
      : null;
}

/// Counts for one trainee over a span of days.
class Tally {
  const Tally(this.present, this.absent);
  final int present;
  final int absent;
  int get days => present + absent;

  /// Present ÷ working days × 100; null when no day was marked yet.
  double? get percent => days == 0 ? null : present * 100 / days;
  bool get short => percent != null && percent! < minPercent;

  Tally operator +(Tally o) => Tally(present + o.present, absent + o.absent);
}

/// One lesson of the day-wise split-up.
class SplitDay {
  const SplitDay({
    required this.week,
    required this.practical,
    required this.theory,
  });
  final int week;
  final String practical;
  final String theory;
}

/// What the diary shows for one date.
class DiaryLine {
  const DiaryLine({
    this.theory = '',
    this.practical = '',
    this.remark = '',
    this.splitDay,
    this.teaching = false,
    this.selfStudy = false,
    this.note = '',
  });
  final String theory;
  final String practical;
  final String remark;
  final int? splitDay; // 1-based day of the split-up
  final bool teaching;
  final bool selfStudy;

  /// A trainee's diary: why there was no class, e.g. the instructor's leave.
  final String note;
}

class Batch {
  Batch({
    required this.id,
    required this.name,
    required this.tradeId,
    required this.start,
    this.institute = '',
    this.splitStartDay = 1,
    List<Trainee>? trainees,
    this.h1,
    this.h2,
    Map<String, DayRecord>? days,
  }) : trainees = [...?trainees],
       days = days ?? {};

  final String id;
  String name;
  String tradeId;
  String institute;

  /// First day of the diary and the register.
  DateTime start;

  /// Split-up day (1-based) taught on the first teaching day.
  int splitStartDay;
  final List<Trainee> trainees;
  DateSpan? h1;
  DateSpan? h2;
  final Map<String, DayRecord> days;

  DayRecord? recordOf(DateTime d) => days[isoDate(d)];

  /// The record for [d], created if missing (for editing).
  DayRecord edit(DateTime d) => days.putIfAbsent(isoDate(d), DayRecord.new);

  void tidy(DateTime d) {
    final r = days[isoDate(d)];
    if (r != null && r.isEmpty) days.remove(isoDate(d));
  }

  DayKind kindOf(DateTime d) {
    final r = recordOf(d);
    if (r?.kind != null) return r!.kind!;
    return defaultOffLabel(d) != null ? DayKind.off : DayKind.working;
  }

  InstructorStatus statusOf(DateTime d) =>
      recordOf(d)?.status ?? InstructorStatus.present;

  /// Label for a non-working day: holiday name, or रविवार etc.
  String offLabel(DateTime d) {
    final r = recordOf(d);
    if (r != null && r.holiday.isNotEmpty) return r.holiday;
    if (kindOf(d) == DayKind.holiday) return 'सुट्टी';
    return defaultOffLabel(d) ?? 'Off';
  }

  bool isMarked(DateTime d) =>
      kindOf(d) == DayKind.working && (recordOf(d)?.marked ?? false);

  /// 'P', 'A', or null when not a marked working day.
  String? mark(DateTime d, String traineeId) {
    if (!isMarked(d)) return null;
    final from = trainees.where((t) => t.id == traineeId).firstOrNull?.from;
    if (from != null && d.isBefore(from)) return null;
    return recordOf(d)!.absent.contains(traineeId) ? 'A' : 'P';
  }

  /// Marks everyone present on [d] (the "All present" button).
  void markAllPresent(DateTime d) {
    edit(d)
      ..marked = true
      ..absent.clear();
  }

  /// How many trainees have [mark] on [d].
  int count(DateTime d, String mark) =>
      trainees.where((t) => this.mark(d, t.id) == mark).length;

  /// Adds [t] to the end. If attendance was taken before [today], they
  /// count from today.
  void addTrainee(Trainee t, DateTime today) {
    final d = dateOnly(today);
    final begun = days.keys.any(
      (k) => parseIso(k).isBefore(d) && isMarked(parseIso(k)),
    );
    trainees.add(begun ? t.withFrom(d) : t);
  }

  /// Which old trainee each new line of [names] may be a correction of, by
  /// line number. A trainee is known by id, so a corrected spelling must not
  /// look like someone new; only the instructor can tell a correction from a
  /// different person, so the form asks.
  Map<int, Trainee> maybeRenamed(List<String> names) {
    final pool = [...trainees];
    final fresh = <int>[];
    for (final (i, n) in names.indexed) {
      final k = pool.indexWhere((t) => t.name == n);
      k >= 0 ? pool.removeAt(k) : fresh.add(i);
    }
    final out = <int, Trainee>{};
    for (final i in fresh) {
      Trainee? same;
      var best = 0.5;
      for (final t in pool) {
        final s = nameLikeness(t.name, names[i]);
        if (s > best) {
          best = s;
          same = t;
        }
      }
      // Or the one on the same line, e.g. when retyped in Marathi.
      if (same == null && names.length == trainees.length) {
        if (pool.contains(trainees[i])) same = trainees[i];
      }
      if (same != null) {
        pool.remove(same);
        out[i] = same;
      }
    }
    return out;
  }

  /// Sets the trainee list from what was typed. A name that stayed, and one
  /// in [renamed], keeps its attendance and app link.
  void setNames(
    List<String> names,
    DateTime today, {
    Map<int, Trainee> renamed = const {},
  }) {
    final taken = {for (final t in renamed.values) t.id};
    final pool = [
      for (final t in trainees)
        if (!taken.contains(t.id)) t,
    ];
    trainees.clear();
    var id = today.microsecondsSinceEpoch;
    for (final (i, n) in names.indexed) {
      final k = pool.indexWhere((t) => t.name == n);
      if (renamed[i] case final t?) {
        trainees.add(t.withName(n));
      } else if (k >= 0) {
        trainees.add(pool.removeAt(k));
      } else {
        addTrainee(Trainee(id: 't${id++}', name: n), today);
      }
    }
  }

  void setAbsent(DateTime d, String traineeId, bool absent) {
    // Marking an earlier day by hand means they were already here.
    final i = trainees.indexWhere((t) => t.id == traineeId);
    if (i >= 0 && (trainees[i].from?.isAfter(d) ?? false)) {
      trainees[i] = trainees[i].withFrom(dateOnly(d));
    }
    final r = edit(d)..marked = true;
    absent ? r.absent.add(traineeId) : r.absent.remove(traineeId);
  }

  Tally tally(String traineeId, DateTime from, DateTime to) {
    var p = 0, a = 0;
    for (final e in days.entries) {
      final d = parseIso(e.key);
      if (d.isBefore(from) || d.isAfter(to)) continue;
      final m = mark(d, traineeId);
      if (m == 'P') p++;
      if (m == 'A') a++;
    }
    return Tally(p, a);
  }

  Tally monthTally(String traineeId, int year, int month) =>
      tally(traineeId, DateTime(year, month, 1), DateTime(year, month + 1, 0));

  /// From the batch start to the end of [month]: the carried-forward total.
  Tally carriedTally(String traineeId, int year, int month) =>
      tally(traineeId, start, DateTime(year, month + 1, 0));

  Tally? halfTally(String traineeId, DateSpan? span) =>
      span == null ? null : tally(traineeId, span.from, span.to);

  /// Average of H1 % and H2 %, as the Excel sheet does it. With only one
  /// half marked so far, that half's %.
  double? totalPercent(String traineeId) {
    final p = [
      halfTally(traineeId, h1)?.percent,
      halfTally(traineeId, h2)?.percent,
    ].whereType<double>().toList();
    if (p.isEmpty) return null;
    return p.reduce((a, b) => a + b) / p.length;
  }

  /// Below 80% in H1 or in H2 (or overall so far if no halves are set).
  bool isShort(String traineeId) {
    if (h1 == null && h2 == null) {
      return tally(traineeId, start, DateTime(9999)).short;
    }
    return (halfTally(traineeId, h1)?.short ?? false) ||
        (halfTally(traineeId, h2)?.short ?? false);
  }

  /// Days the instructor worked on holidays, minus comp offs taken.
  int get compOffBalance {
    var w = 0, c = 0;
    for (final r in days.values) {
      if (r.status == InstructorStatus.workedHoliday) w++;
      if (r.status == InstructorStatus.compOff) c++;
    }
    return w - c;
  }

  /// Which split-up day (0-based) is taught on each teaching date: only
  /// working days with the instructor present move the split-up on.
  Map<String, int> splitMap(int total, {DateTime? until}) {
    final out = <String, int>{};
    var k = splitStartDay - 1;
    final end = until ?? start.add(const Duration(days: 1500));
    for (
      var d = start;
      !d.isAfter(end) && k < total;
      d = d.add(const Duration(days: 1))
    ) {
      d = dateOnly(d);
      if (kindOf(d) != DayKind.working) continue;
      if (statusOf(d) != InstructorStatus.present) continue;
      out[isoDate(d)] = k++;
    }
    return out;
  }

  /// The diary line for [d]. With [traineeId], as that trainee's diary.
  DiaryLine diary(
    DateTime d,
    List<SplitDay> split,
    Map<String, int> map, {
    String? traineeId,
  }) {
    final r = recordOf(d);
    final kind = kindOf(d);
    final st = statusOf(d);
    if (d.isBefore(start)) return const DiaryLine();
    if (kind != DayKind.working) {
      final label = offLabel(d);
      return DiaryLine(
        remark: st == InstructorStatus.workedHoliday && traineeId == null
            ? 'सुट्टीच्या दिवशी काम – $label'
            : label,
      );
    }
    // Only a day whose attendance was taken says present or absent.
    final m = traineeId == null ? null : mark(d, traineeId);
    if (m == 'A') return const DiaryLine(remark: 'गैरहजर (Absent)');
    final here = m == 'P' ? 'हजर' : '';
    if (st.away) {
      return traineeId != null
          ? DiaryLine(
              theory: 'स्वयं अध्ययन (Self study)',
              practical: 'स्वयं अध्ययन (Self study)',
              remark: here,
              selfStudy: true,
              note: st == InstructorStatus.od
                  ? 'निदेशक OD वर (Instructor on duty outside)'
                  : 'निदेशक रजेवर (Instructor on leave)',
            )
          : DiaryLine(remark: st.code);
    }
    final i = map[isoDate(d)];
    if (i == null || i >= split.length) {
      return DiaryLine(
        theory: r?.theory ?? '',
        practical: r?.practical ?? '',
        remark: here,
        teaching: true,
      );
    }
    final s = split[i];
    return DiaryLine(
      theory: (r?.theory.isNotEmpty ?? false) ? r!.theory : s.theory,
      practical: (r?.practical.isNotEmpty ?? false)
          ? r!.practical
          : s.practical,
      remark: here,
      splitDay: i + 1,
      teaching: true,
    );
  }

  /// What the linked trainee [traineeId] may see: this batch with only their
  /// own name and absences. The kind of leave the instructor took is left out.
  Batch forTrainee(String traineeId) {
    final days = <String, DayRecord>{};
    for (final e in this.days.entries) {
      final r = DayRecord.fromJson(e.value.toJson());
      r.absent.removeWhere((id) => id != traineeId);
      if (r.status.away && r.status != InstructorStatus.od) {
        r.status = InstructorStatus.cl;
      }
      if (r.status == InstructorStatus.workedHoliday) {
        r.status = InstructorStatus.present;
      }
      if (!r.isEmpty) days[e.key] = r;
    }
    return Batch(
      id: id,
      name: name,
      tradeId: tradeId,
      institute: institute,
      start: start,
      splitStartDay: splitStartDay,
      trainees: [
        for (final t in trainees)
          if (t.id == traineeId) t,
      ],
      h1: h1,
      h2: h2,
      days: days,
    );
  }

  /// Takes over everything in [o], keeping this object, because open screens
  /// hold on to it.
  void copyFrom(Batch o) {
    name = o.name;
    tradeId = o.tradeId;
    institute = o.institute;
    start = o.start;
    splitStartDay = o.splitStartDay;
    h1 = o.h1;
    h2 = o.h2;
    final t = [...o.trainees];
    trainees
      ..clear()
      ..addAll(t);
    final d = {...o.days};
    days
      ..clear()
      ..addAll(d);
  }

  /// Both this copy and [o] (from another device) were changed since they
  /// last matched. This one wins, but days and trainees that only [o] has are
  /// kept, so attendance taken on either device is not lost.
  void mergeMissing(Batch o) {
    for (final e in o.days.entries) {
      final mine = days[e.key];
      if (mine == null || (!mine.marked && e.value.marked)) {
        days[e.key] = e.value;
      }
    }
    for (final t in o.trainees) {
      final i = trainees.indexWhere((x) => x.id == t.id);
      if (i < 0) {
        trainees.add(t);
      } else if (!trainees[i].linked && t.linked) {
        trainees[i] = trainees[i].withUid(t.uid);
      }
    }
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'n': name,
    't': tradeId,
    'i': institute,
    's': isoDate(start),
    'sd': splitStartDay,
    'tr': trainees.map((t) => t.toJson()).toList(),
    'h1': h1?.toJson(),
    'h2': h2?.toJson(),
    'd': {for (final e in days.entries) e.key: e.value.toJson()},
  };

  static Batch fromJson(Map j) => Batch(
    id: j['id'] as String,
    name: j['n'] as String,
    tradeId: j['t'] as String,
    institute: (j['i'] as String?) ?? '',
    start: parseIso(j['s'] as String),
    splitStartDay: (j['sd'] as int?) ?? 1,
    trainees: [
      for (final t in (j['tr'] as List? ?? const []))
        Trainee.fromJson(t as Map),
    ],
    h1: DateSpan.fromJson(j['h1']),
    h2: DateSpan.fromJson(j['h2']),
    days: {
      for (final e in ((j['d'] as Map?) ?? const {}).entries)
        e.key as String: DayRecord.fromJson(e.value as Map),
    },
  );
}
