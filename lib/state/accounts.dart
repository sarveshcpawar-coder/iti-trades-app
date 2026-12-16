import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/account.dart';
import '../models/register.dart';

/// The online part of accounts: OTP, saved profiles, and join requests.
/// The test version uses [PreviewAccounts], which keeps everything on this
/// device and accepts the OTP 123456. The launch version will talk to the
/// server and send a real SMS.
abstract class AccountService {
  /// Sends a one-time password to [phone] by SMS.
  Future<void> sendOtp(String phone);

  /// True if [otp] is the code sent to [phone].
  Future<bool> verifyOtp(String phone, String otp);

  /// The account for [phone], or null if this number has not signed up.
  Future<Profile?> find(String phone);

  Future<void> save(Profile p);

  /// The instructor who owns class [code], or null.
  Future<Profile?> instructorByCode(String code);

  Future<void> sendJoin(JoinRequest r);

  /// Requests sent to instructor class [code], newest first.
  Future<List<JoinRequest>> requestsFor(String code);

  /// The latest request sent by trainee [phone], or null.
  Future<JoinRequest?> requestBy(String phone);

  Future<void> updateRequest(JoinRequest r);

  /// The batch a linked trainee belongs to, read from the instructor.
  Future<Batch?> batchFor(JoinRequest r);
}

class PreviewAccounts implements AccountService {
  static const testOtp = '123456';
  static const _profiles = 'srv_profiles';
  static const _joins = 'srv_joins';

  Future<Map<String, dynamic>> _readProfiles() async {
    final prefs = await SharedPreferences.getInstance();
    return jsonDecode(prefs.getString(_profiles) ?? '{}')
        as Map<String, dynamic>;
  }

  Future<List<JoinRequest>> _readJoins() async {
    final prefs = await SharedPreferences.getInstance();
    return [
      for (final j in jsonDecode(prefs.getString(_joins) ?? '[]') as List)
        JoinRequest.fromJson(j as Map),
    ];
  }

  Future<void> _writeJoins(List<JoinRequest> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _joins,
      jsonEncode([for (final r in list) r.toJson()]),
    );
  }

  @override
  Future<void> sendOtp(String phone) async {}

  @override
  Future<bool> verifyOtp(String phone, String otp) async =>
      otp.trim() == testOtp;

  @override
  Future<Profile?> find(String phone) async {
    final j = (await _readProfiles())[phone];
    return j == null ? null : Profile.fromJson(j as Map);
  }

  @override
  Future<void> save(Profile p) async {
    final all = await _readProfiles();
    all[p.phone] = p.toJson();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profiles, jsonEncode(all));
  }

  @override
  Future<Profile?> instructorByCode(String code) async {
    final c = code.trim().toUpperCase();
    for (final j in (await _readProfiles()).values) {
      final p = Profile.fromJson(j as Map);
      if (p.role == Role.instructor && p.code == c) return p;
    }
    return null;
  }

  @override
  Future<void> sendJoin(JoinRequest r) async {
    final list = await _readJoins()
      ..removeWhere(
        (x) =>
            x.trainee.phone == r.trainee.phone &&
            x.status == JoinStatus.pending,
      );
    await _writeJoins([...list, r]);
  }

  @override
  Future<List<JoinRequest>> requestsFor(String code) async =>
      (await _readJoins()).where((r) => r.code == code).toList()
        ..sort((a, b) => b.sent.compareTo(a.sent));

  @override
  Future<JoinRequest?> requestBy(String phone) async {
    final mine = (await _readJoins())
        .where((r) => r.trainee.phone == phone)
        .toList();
    if (mine.isEmpty) return null;
    mine.sort((a, b) => a.sent.compareTo(b.sent));
    return mine.last;
  }

  @override
  Future<void> updateRequest(JoinRequest r) async {
    final list = await _readJoins();
    final i = list.indexWhere(
      (x) =>
          x.trainee.phone == r.trainee.phone &&
          x.code == r.code &&
          x.sent == r.sent,
    );
    if (i >= 0) list[i] = r;
    await _writeJoins(list);
  }

  @override
  Future<Batch?> batchFor(JoinRequest r) async {
    if (r.status != JoinStatus.linked) return null;
    final prefs = await SharedPreferences.getInstance();
    try {
      for (final b
          in jsonDecode(prefs.getString('register_v1') ?? '[]') as List) {
        final batch = Batch.fromJson(b as Map);
        if (batch.id == r.batchId) return batch;
      }
    } catch (_) {}
    return null;
  }
}
