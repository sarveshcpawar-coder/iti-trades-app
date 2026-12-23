/// Accounts: who someone is (sign-up details), and the requests trainees
/// send to join an instructor's class. Pure Dart, no Flutter.
library;

import 'dart:math';

enum Role { instructor, trainee }

/// What a person fills in once, at sign-up. After that they log in with
/// their Google account.
class Profile {
  const Profile({
    this.uid = '',
    required this.role,
    required this.first,
    this.middle = '',
    required this.last,
    this.nameMr = '',
    required this.iti,
    this.dob,
    required this.phone,
    this.email = '',
    this.trades = const [],
    this.code = '',
    this.teacher = '',
  });

  /// The account's online id. Empty for a profile saved before Google login.
  final String uid;
  final Role role;
  final String first, middle, last;

  /// The full name in Marathi, shown in brackets after the English name.
  final String nameMr;

  /// Name of the ITI.
  final String iti;

  /// Always set at sign-up. Left out of what an instructor is shown.
  final DateTime? dob;

  /// 10-digit Indian mobile number, without +91. Typed in, not checked.
  final String phone;

  /// The Gmail address of the Google login.
  final String email;

  /// Trade ids. Chosen after the first login. Instructors may have several.
  final List<String> trades;

  /// Instructors: the class code trainees enter to join. Empty for trainees.
  final String code;

  /// Trainees: the [uid] of the instructor they asked to join. '' if none.
  final String teacher;

  String get fullName =>
      [first, middle, last].where((p) => p.trim().isNotEmpty).join(' ');

  /// "Rahul Suresh More (राहुल सुरेश मोरे)".
  String get nameWithMr => nameMr.isEmpty ? fullName : '$fullName ($nameMr)';

  Profile copyWith({
    String? uid,
    String? email,
    List<String>? trades,
    String? code,
    String? teacher,
  }) => Profile(
    uid: uid ?? this.uid,
    role: role,
    first: first,
    middle: middle,
    last: last,
    nameMr: nameMr,
    iti: iti,
    dob: dob,
    phone: phone,
    email: email ?? this.email,
    trades: trades ?? this.trades,
    code: code ?? this.code,
    teacher: teacher ?? this.teacher,
  );

  Map<String, Object> toJson() => {
    'uid': uid,
    'role': role.name,
    'first': first,
    'middle': middle,
    'last': last,
    'mr': nameMr,
    'iti': iti,
    if (dob != null) 'dob': dob!.toIso8601String().substring(0, 10),
    'phone': phone,
    'email': email,
    'trades': trades,
    'code': code,
    'teacher': teacher,
  };

  /// What the instructor gets with a join request: enough to recognise the
  /// trainee, without the date of birth.
  Map<String, Object> toRequestJson() => toJson()
    ..remove('dob')
    ..remove('code')
    ..remove('teacher');

  static Profile fromJson(Map j) => Profile(
    uid: (j['uid'] ?? '') as String,
    role: Role.values.byName(j['role'] as String),
    first: j['first'] as String,
    middle: (j['middle'] ?? '') as String,
    last: j['last'] as String,
    nameMr: (j['mr'] ?? '') as String,
    iti: (j['iti'] ?? '') as String,
    dob: j['dob'] == null ? null : DateTime.parse(j['dob'] as String),
    phone: j['phone'] as String,
    email: (j['email'] ?? '') as String,
    trades: [for (final t in (j['trades'] ?? const []) as List) t as String],
    code: (j['code'] ?? '') as String,
    teacher: (j['teacher'] ?? '') as String,
  );
}

/// Checks a sign-up form. Returns the first problem, or null if all is fine.
String? checkSignUp({
  required String first,
  required String last,
  required String iti,
  required DateTime? dob,
  required String phone,
  required String email,
  DateTime? today,
}) {
  if (first.trim().isEmpty) return 'Please enter your first name';
  if (last.trim().isEmpty) return 'Please enter your last name';
  if (iti.trim().isEmpty) return 'Please enter the name of your ITI';
  if (dob == null) return 'Please choose your date of birth';
  final now = today ?? DateTime.now();
  if (dob.isAfter(DateTime(now.year - 13, now.month, now.day))) {
    return 'Please check the date of birth';
  }
  if (!isMobile(phone)) return 'Please enter a 10-digit mobile number';
  final e = email.trim();
  if (e.isNotEmpty && !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(e)) {
    return 'Please check the email address';
  }
  return null;
}

/// Indian mobile numbers: 10 digits starting with 6, 7, 8 or 9.
bool isMobile(String s) => RegExp(r'^[6-9]\d{9}$').hasMatch(s);

/// Keeps the digits of what was typed and drops a leading +91 / 0.
String cleanPhone(String s) {
  var d = s.replaceAll(RegExp(r'\D'), '');
  if (d.length == 12 && d.startsWith('91')) d = d.substring(2);
  if (d.length == 11 && d.startsWith('0')) d = d.substring(1);
  return d;
}

/// A new instructor code like "KA7Q4M": easy to read out in class (no 0/O,
/// 1/I/L).
String newClassCode([Random? rnd]) {
  const chars = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
  final r = rnd ?? Random.secure();
  return 'K${List.generate(5, (_) => chars[r.nextInt(chars.length)]).join()}';
}

enum JoinStatus { pending, linked, declined }

/// A class code and whose it is.
class ClassInfo {
  const ClassInfo({required this.code, required this.uid, required this.name});
  final String code;

  /// The instructor's account.
  final String uid;
  final String name;
}

/// A trainee asked to join an instructor's class with the class code.
class JoinRequest {
  const JoinRequest({
    required this.code,
    required this.teacher,
    this.teacherName = '',
    required this.trainee,
    required this.sent,
    this.status = JoinStatus.pending,
    this.batchId = '',
    this.traineeId = '',
  });

  final String code;

  /// The instructor's account id, and name to show the trainee.
  final String teacher;
  final String teacherName;
  final Profile trainee;
  final DateTime sent;
  final JoinStatus status;

  /// Once linked: which batch and which row of it.
  final String batchId;
  final String traineeId;

  JoinRequest answered(
    JoinStatus status, {
    String batchId = '',
    String traineeId = '',
  }) => JoinRequest(
    code: code,
    teacher: teacher,
    teacherName: teacherName,
    trainee: trainee,
    sent: sent,
    status: status,
    batchId: batchId,
    traineeId: traineeId,
  );

  Map<String, Object> toJson() => {
    'code': code,
    'teacher': teacher,
    'teacherName': teacherName,
    'trainee': trainee.toRequestJson(),
    'sent': sent.toUtc().toIso8601String(),
    'status': status.name,
    'batch': batchId,
    'tid': traineeId,
  };

  static JoinRequest fromJson(Map j) => JoinRequest(
    code: j['code'] as String,
    teacher: j['teacher'] as String,
    teacherName: (j['teacherName'] ?? '') as String,
    trainee: Profile.fromJson(j['trainee'] as Map),
    sent: DateTime.parse(j['sent'] as String),
    status: JoinStatus.values.byName(j['status'] as String),
    batchId: (j['batch'] ?? '') as String,
    traineeId: (j['tid'] ?? '') as String,
  );
}

String _norm(String s) => s
    .toLowerCase()
    .replaceAll(RegExp(r'[^a-zऀ-ॿ ]'), ' ')
    .split(RegExp(r'\s+'))
    .where((w) => w.isNotEmpty)
    .join(' ');

/// How well a name typed by the instructor matches a trainee's sign-up name:
/// the number of words they share (first, middle, last). 0 = no match.
int nameScore(String registerName, Profile p) {
  final a = _norm(registerName).split(' ').toSet()..remove('');
  final b = {..._norm(p.fullName).split(' '), ..._norm(p.nameMr).split(' ')}
    ..remove('');
  return a.intersection(b).length;
}

/// The index in [names] that best matches [p], or -1 if none shares a word.
/// Ties go to the first.
int bestMatch(List<String> names, Profile p) {
  var best = -1, score = 0;
  for (var i = 0; i < names.length; i++) {
    final s = nameScore(names[i], p);
    if (s > score) {
      best = i;
      score = s;
    }
  }
  return best;
}
