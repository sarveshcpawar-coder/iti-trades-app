import 'dart:convert';

import '../models/account.dart';
import '../models/register.dart';
import '../services/cloud_store.dart';
import '../services/identity.dart';

/// The online part of accounts: login, profiles, class codes, join requests,
/// and what a linked trainee sees. `firebase/firestore.rules` decides who may
/// read or write each of these:
///
/// - `users/<uid>`: the person's own profile
/// - `users/<uid>/data/app`: their scores, progress and saved videos
/// - `users/<uid>/batches/<id>`: an instructor's register, for their devices
/// - `classes/<code>`: whose class code it is
/// - `teachers/<uid>/requests/<trainee uid>`: a request to join
/// - `teachers/<uid>/shared/<trainee uid>`: that trainee's own attendance and
///   diary, written by the instructor's app
class Accounts {
  Accounts({required this.store, required this.identity});

  /// Everything in memory: tests and the browser preview.
  Accounts.preview() : this(store: MemoryStore(), identity: PreviewIdentity());

  final CloudStore store;
  final Identity identity;

  static String _batch(String uid, String id) => 'users/$uid/batches/$id';
  static String _request(String teacher, String trainee) =>
      'teachers/$teacher/requests/$trainee';
  static String _shared(String teacher, String trainee) =>
      'teachers/$teacher/shared/$trainee';

  /// The profile of account [uid], or null if it has not signed up.
  Future<Profile?> find(String uid) async {
    final d = await store.get('users/$uid');
    return d == null ? null : Profile.fromJson(d.data);
  }

  /// Saves [p]. An instructor's class code shows the same name.
  Future<void> save(Profile p) => store.commit([
    CloudWrite.set('users/${p.uid}', p.toJson()),
    if (p.role == Role.instructor && p.code.isNotEmpty) _code(p),
  ]);

  static CloudWrite _code(Profile p, {String? ifVersion}) => CloudWrite.set(
    'classes/${p.code}',
    {'uid': p.uid, 'name': p.fullName},
    ifVersion: ifVersion,
  );

  /// Saves a new account. An instructor also gets a class code nobody has.
  Future<Profile> create(Profile p) async {
    if (p.role == Role.trainee) {
      await save(p);
      return p;
    }
    for (var tries = 0; ; tries++) {
      final withCode = p.copyWith(code: newClassCode());
      try {
        await store.commit([
          _code(withCode, ifVersion: ''),
          CloudWrite.set('users/${p.uid}', withCode.toJson()),
        ]);
        return withCode;
      } on CloudConflict {
        if (tries >= 4) rethrow;
      }
    }
  }

  Future<ClassInfo?> classByCode(String code) async {
    // Anything else could not be a code, and might not be a valid address.
    if (!RegExp(r'^[A-Z0-9]{6}$').hasMatch(code)) return null;
    final d = await store.get('classes/$code');
    return d == null
        ? null
        : ClassInfo(
            code: code,
            uid: d.data['uid'] as String,
            name: d.data['name'] as String,
          );
  }

  /// Trainee: asks to join, and remembers which instructor on the profile.
  Future<void> sendJoin(JoinRequest r, Profile me) => store.commit([
    // A trainee has one class: a request to an earlier instructor goes away.
    if (me.teacher.isNotEmpty && me.teacher != r.teacher)
      ..._leave(me.teacher, me.uid),
    CloudWrite.set(_request(r.teacher, me.uid), r.toJson()),
    CloudWrite.set('users/${me.uid}', me.copyWith(teacher: r.teacher).toJson()),
  ]);

  /// The person's scores, progress and saved videos, or null.
  Future<Map<String, Object?>?> personal(String uid) async {
    final d = await store.get('users/$uid/data/app');
    return d == null
        ? null
        : jsonDecode(d.data['json'] as String) as Map<String, dynamic>;
  }

  Future<void> savePersonal(String uid, Map<String, Object?> data) =>
      store.commit([
        CloudWrite.set('users/$uid/data/app', {'json': jsonEncode(data)}),
      ]);

  static List<CloudWrite> _leave(String teacher, String trainee) => [
    CloudWrite.delete(_request(teacher, trainee)),
    CloudWrite.delete(_shared(teacher, trainee)),
  ];

  /// Trainee: takes back a request, or leaves the class.
  Future<void> leave(Profile me) => store.commit([
    ..._leave(me.teacher, me.uid),
    CloudWrite.set('users/${me.uid}', me.copyWith(teacher: '').toJson()),
  ]);

  /// Trainee: the request they sent, or null.
  Future<JoinRequest?> myRequest(Profile me) async {
    if (me.teacher.isEmpty) return null;
    final d = await store.get(_request(me.teacher, me.uid));
    return d == null ? null : JoinRequest.fromJson(d.data);
  }

  /// Trainee: their own attendance and diary, or null if nothing is shared.
  Future<Batch?> myBatch(Profile me) async {
    final d = await store.get(_shared(me.teacher, me.uid));
    return d == null ? null : _parse(d);
  }

  /// Instructor: every request, newest first.
  Future<List<JoinRequest>> requestsFor(String teacher) async => [
    for (final d in await store.list('teachers/$teacher/requests'))
      JoinRequest.fromJson(d.data),
  ]..sort((a, b) => b.sent.compareTo(a.sent));

  static Map<String, Object> _answer(JoinRequest r) => {
    'status': r.status.name,
    'batch': r.batchId,
    'tid': r.traineeId,
  };

  /// Instructor: links [r] and shares the trainee's part of [batch] at once.
  Future<void> link(JoinRequest r, Batch batch) => store.commit([
    CloudWrite.update(_request(r.teacher, r.trainee.uid), _answer(r)),
    CloudWrite.set(
      _shared(r.teacher, r.trainee.uid),
      _json(batch.forTrainee(r.traineeId)),
    ),
  ]);

  /// Instructor: declines [r], or stops sharing with a linked trainee.
  Future<void> decline(JoinRequest r) => store.commit([
    CloudWrite.update(
      _request(r.teacher, r.trainee.uid),
      _answer(r.answered(JoinStatus.declined)),
    ),
    CloudWrite.delete(_shared(r.teacher, r.trainee.uid)),
  ]);

  /// Instructor: saves what trainees see. A null batch stops the sharing.
  Future<void> share(String teacher, Map<String, Batch?> byTrainee) async {
    final all = [
      for (final e in byTrainee.entries)
        e.value == null
            ? CloudWrite.delete(_shared(teacher, e.key))
            : CloudWrite.set(_shared(teacher, e.key), _json(e.value!)),
    ];
    // One commit holds up to 10 MB: 20 trainees stay far below it.
    for (var i = 0; i < all.length; i += 20) {
      await store.commit(all.skip(i).take(20).toList());
    }
  }

  static Map<String, Object> _json(Batch b) => {'json': jsonEncode(b.toJson())};
  static Batch _parse(CloudDoc d) =>
      Batch.fromJson(jsonDecode(d.data['json'] as String) as Map);

  /// Instructor: the register as last saved from any of their devices, with
  /// the version of each batch.
  Future<List<(Batch, String)>> register(String uid) async => [
    for (final d in await store.list('users/$uid/batches'))
      (_parse(d), d.version),
  ];

  /// Saves [b] if the online copy is still at [ifVersion] ('' = not there).
  /// Gives the new version; throws [CloudConflict] if it changed.
  Future<String> saveBatch(String uid, Batch b, String ifVersion) async =>
      (await store.commit([
        CloudWrite.set(_batch(uid, b.id), _json(b), ifVersion: ifVersion),
      ])).single;

  Future<void> deleteBatch(String uid, String id) =>
      store.commit([CloudWrite.delete(_batch(uid, id))]);

  /// Deletes everything kept online for [p], then the login itself. False,
  /// with nothing deleted, if Google asked for the login again and the person
  /// went back.
  Future<bool> delete(Profile p) async {
    if (!await identity.confirm()) return false;
    final paths = <String>[
      if (p.role == Role.instructor) ...[
        for (final c in [
          'users/${p.uid}/batches',
          'teachers/${p.uid}/shared',
          'teachers/${p.uid}/requests',
        ])
          for (final d in await store.list(c)) d.path,
        if (p.code.isNotEmpty) 'classes/${p.code}',
      ] else if (p.teacher.isNotEmpty) ...[
        _request(p.teacher, p.uid),
        _shared(p.teacher, p.uid),
      ],
      'users/${p.uid}/data/app',
      'users/${p.uid}',
    ];
    for (var i = 0; i < paths.length; i += 100) {
      await store.commit([
        for (final x in paths.skip(i).take(100)) CloudWrite.delete(x),
      ]);
    }
    await identity.delete();
    return true;
  }
}
