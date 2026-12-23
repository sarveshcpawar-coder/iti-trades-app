import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:iti_trades/models/account.dart';

Profile person(
  Role role,
  String phone,
  String first,
  String last, {
  String middle = '',
}) => Profile(
  role: role,
  first: first,
  middle: middle,
  last: last,
  iti: 'Govt ITI',
  phone: phone,
);

void main() {
  group('sign-up rules', () {
    String? check({
      String first = 'Rahul',
      String last = 'More',
      String iti = 'Govt ITI',
      String phone = '9876543210',
    }) => checkSignUp(first: first, last: last, iti: iti, phone: phone);

    test('needs first, last, ITI and a mobile', () {
      expect(check(), isNull);
      expect(check(first: ' '), contains('first name'));
      expect(check(last: ''), contains('last name'));
      expect(check(iti: ''), contains('ITI'));
      expect(check(phone: '12345'), contains('mobile'));
      expect(check(phone: '5876543210'), contains('mobile'));
    });
    test('cleans typed numbers', () {
      expect(cleanPhone('+91 98765 43210'), '9876543210');
      expect(cleanPhone('09876543210'), '9876543210');
    });
    test('class codes are 6 easy characters', () {
      final c = newClassCode(Random(1));
      expect(c, hasLength(6));
      expect(RegExp(r'[01OIL]').hasMatch(c.substring(1)), isFalse);
    });
    test('suggests the register name that matches the sign-up name', () {
      final p = person(
        Role.trainee,
        '9000000001',
        'Rahul',
        'More',
        middle: 'Suresh',
      );
      expect(bestMatch(['ASHA PATIL', 'MORE RAHUL S', 'SIMA SHAIKH'], p), 1);
      expect(bestMatch(['ASHA PATIL'], p), -1);
    });
    test('Marathi name shows in brackets', () {
      final p = Profile(
        role: Role.trainee,
        first: 'Rahul',
        last: 'More',
        nameMr: 'राहुल मोरे',
        iti: 'x',
        phone: '9000000001',
      );
      expect(p.nameWithMr, 'Rahul More (राहुल मोरे)');
      expect(Profile.fromJson(p.toJson()).nameWithMr, p.nameWithMr);
    });
  });
}
