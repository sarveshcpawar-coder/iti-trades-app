import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:iti_trades/models/account.dart';
import 'package:iti_trades/models/register.dart';
import 'package:iti_trades/services/cloud_store.dart';
import 'package:iti_trades/services/identity.dart';
import 'package:iti_trades/state/accounts.dart';

/// The app's own online code against the real database rules. Needs the
/// Firestore emulator, so it is skipped without it:
///
///     firebase emulators:exec --only firestore --project demo-kaushalya \
///       "flutter test test/firestore_rules_test.dart"
///
/// from a folder whose firebase.json points at firebase/firestore.rules.
void main() {
  final host = Platform.environment['FIRESTORE_EMULATOR_HOST'];

  String seg(Object o) =>
      base64Url.encode(utf8.encode(jsonEncode(o))).replaceAll('=', '');
  FirestoreStore store(String uid, {String provider = 'google.com'}) =>
      FirestoreStore(
        projectId: 'demo-kaushalya',
        host: Uri.parse('http://$host'),
        // The emulator accepts unsigned tokens.
        token: () async =>
            '${seg({'alg': 'none', 'typ': 'JWT'})}.${seg({
              'iss': 'https://securetoken.google.com/demo-kaushalya',
              'aud': 'demo-kaushalya',
              'sub': uid,
              'user_id': uid,
              'email': '$uid@gmail.com',
              'iat': 0,
              'exp': 4102444800,
              'firebase': {'sign_in_provider': provider, 'identities': {}},
            })}.',
      );
  Accounts as(String uid) =>
      Accounts(store: store(uid), identity: PreviewIdentity());
  Profile person(String uid, Role role) => Profile(
    uid: uid,
    role: role,
    first: uid,
    last: 'X',
    iti: 'ITI',
    phone: '9800000000',
    email: '$uid@gmail.com',
  );
  final denied = throwsA(
    isA<http.ClientException>().having(
      (e) => e.message,
      'message',
      contains('403'),
    ),
  );

  test('who may read and write what', () async {
    HttpOverrides.global = null;
    final n = DateTime.now().millisecondsSinceEpoch;
    final (t, k, o) = ('t$n', 'k$n', 'o$n');
    final teacher = await as(t).create(person(t, Role.instructor));
    var kid = await as(k).create(person(k, Role.trainee));
    await as(o).create(person(o, Role.trainee));

    expect((await as(t).find(t))!.code, teacher.code);
    expect(await as(k).classByCode('ZZZZZZ'), isNull);
    final c = (await as(k).classByCode(teacher.code))!;
    expect(c.uid, t);

    // A register, and the version check.
    final b = Batch(
      id: 'b1',
      name: 'प्लंबर',
      tradeId: 'plumber',
      start: DateTime(2026, 9, 1),
      trainees: const [Trainee(id: 'r', name: 'RAHUL')],
    )..markAllPresent(DateTime(2026, 9, 1));
    final v = await as(t).saveBatch(t, b, '');
    await expectLater(as(t).saveBatch(t, b, ''), throwsA(isA<CloudConflict>()));
    b.institute = 'Govt ITI'; // the same data again would keep its version
    final v2 = await as(t).saveBatch(t, b, v);
    await expectLater(as(t).saveBatch(t, b, v), throwsA(isA<CloudConflict>()));
    final (got, gotV) = (await as(t).register(t)).single;
    expect(got.name, 'प्लंबर');
    expect(gotV, v2);
    await expectLater(as(o).register(t), denied);
    await as(t).savePersonal(t, {'course_year': 2});
    expect(await as(t).personal(t), {'course_year': 2});
    await expectLater(as(o).personal(t), denied);

    // Joining.
    final r = JoinRequest(
      code: c.code,
      teacher: t,
      teacherName: c.name,
      trainee: kid,
      sent: DateTime.now(),
    );
    await as(k).sendJoin(r, kid);
    kid = (await as(k).find(k))!;
    expect(kid.teacher, t);
    await expectLater(as(o).requestsFor(t), denied);
    await expectLater(as(k).requestsFor(t), denied);
    // The trainee cannot let themselves in, nor ask in another's name.
    await expectLater(
      as(k).store.commit([
        CloudWrite.update('teachers/$t/requests/$k', {'status': 'linked'}),
      ]),
      denied,
    );
    await expectLater(
      as(o).store.commit([
        CloudWrite.set('teachers/$t/requests/$o', {
          ...r.toJson(),
          'trainee': {...kid.toRequestJson(), 'uid': o},
        }),
      ]),
      denied,
    );
    final asked = (await as(t).requestsFor(t)).single;
    await as(
      t,
    ).link(asked.answered(JoinStatus.linked, batchId: 'b1', traineeId: 'r'), b);
    expect((await as(k).myRequest(kid))!.status, JoinStatus.linked);
    expect((await as(k).myBatch(kid))!.trainees.single.name, 'RAHUL');
    await expectLater(as(o).store.get('teachers/$t/shared/$k'), denied);
    await expectLater(
      as(k).store.commit([
        CloudWrite.set('teachers/$t/shared/$k', {'json': '{}'}),
      ]),
      denied,
    );
    // The instructor cannot change what the trainee wrote about themselves.
    await expectLater(
      as(t).store.commit([
        CloudWrite.update('teachers/$t/requests/$k', {'teacherName': 'x'}),
      ]),
      denied,
    );
    await as(t).share(t, {k: b});

    // Codes cannot be listed or taken over.
    await expectLater(as(o).store.list('classes'), denied);
    await expectLater(
      as(o).store.commit([
        CloudWrite.set('classes/${teacher.code}', {'uid': o, 'name': 'x'}),
      ]),
      denied,
    );

    // The nameless sign-in for PDFs gets nothing of this.
    final anon = store(k, provider: 'anonymous');
    await expectLater(anon.get('users/$k'), denied);
    await expectLater(anon.get('classes/${teacher.code}'), denied);
    expect(await anon.get('docs/none.pdf'), isNull);
    await expectLater(anon.list('docs'), denied);

    // Unlinking, leaving and deleting.
    await as(t).decline(asked);
    expect(await as(k).myBatch(kid), isNull);
    await as(k).leave(kid);
    expect(await as(t).requestsFor(t), isEmpty);
    await as(k).delete(kid);
    await as(t).delete(teacher);
    expect(await as(t).find(t), isNull);
    expect(await as(t).register(t), isEmpty);
    expect(await as(k).classByCode(teacher.code), isNull);
  }, skip: host == null ? 'needs the Firestore emulator' : false);
}
