import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart' show sha1;

import 'package:flutter/foundation.dart' show compute;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/account.dart';
import '../models/catalog.dart';
import '../models/entitlements.dart';
import '../models/labs.dart';
import '../models/mock_test.dart';
import '../models/register.dart';
import '../models/video_manifest.dart';
import '../models/videos.dart';
import '../services/documents.dart';
import '../services/cloud_store.dart' show CloudConflict;
import '../services/fetch_text.dart';
import '../services/identity.dart' show LoginEnded, SignedIn;
import '../services/online_content.dart';
import '../services/reminders.dart';
import '../theme.dart' show K;
import 'accounts.dart';

export '../models/account.dart' show Role;

class AppUser {
  const AppUser({required this.name, required this.phone, required this.role});
  final String name;
  final String phone;
  final Role role;

  String get firstName => name.trim().split(RegExp(r'\s+')).first;

  String get initials => name
      .trim()
      .split(RegExp(r'\s+'))
      .where((p) => p.isNotEmpty)
      .take(2)
      .map((p) => p[0].toUpperCase())
      .join();
}

/// Where purchases come from. The test version uses [PreviewStore], which
/// unlocks without payment. The Play Store build will use Google Play Billing.
abstract class PurchaseStore {
  Future<Set<Product>> load();
  Future<bool> buy(Iterable<Product> items);
  Future<void> clear();
}

class PreviewStore implements PurchaseStore {
  static const _key = 'preview_purchases';

  @override
  Future<Set<Product>> load() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_key) ?? [])
        .map(Product.fromPlayId)
        .whereType<Product>()
        .toSet();
  }

  @override
  Future<bool> buy(Iterable<Product> items) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key) ?? [];
    await prefs.setStringList(
      _key,
      {...list, ...items.map((p) => p.playId)}.toList(),
    );
    return true;
  }

  @override
  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}

class Order {
  const Order({
    required this.id,
    required this.items,
    required this.total,
    required this.date,
  });
  final String id;
  final List<Product> items;
  final int total;
  final DateTime date;
}

/// App-wide state: who is signed in, what they own, and their cart.
class AppState extends ChangeNotifier {
  AppState({
    PurchaseStore? store,
    Accounts? accounts,
    Documents? documents,
    OnlineContent? online,
    this.prices = const PriceList(),
    this.syncDelay = const Duration(seconds: 3),
    this.reminders,
  }) : store = store ?? PreviewStore(),
       accounts = accounts ?? Accounts.preview(),
       documents = documents ?? Documents(),
       online = online ?? OnlineContent();

  final PurchaseStore store;
  final Accounts accounts;

  /// Null where the device cannot show reminders.
  final Reminders? reminders;

  /// The PDFs, downloaded when first opened.
  final Documents documents;

  /// Sign-up details of the person logged in. Null in some tests, which only
  /// have a name and a number.
  Profile? profile;

  /// True right after the first login, until a trade is chosen.
  bool get needsTrade => profile != null && profile!.trades.isEmpty;

  /// Instructors: trainees asking to join their class.
  List<JoinRequest> joinRequests = [];

  /// Trainees: their join request, and once linked, their own part of the
  /// batch: attendance, diary, holidays and the instructor's leave.
  JoinRequest? myJoin;

  /// Trainee: the name of the instructor they are linked to, or ''.
  String get instructorName =>
      myJoin?.status == JoinStatus.linked ? myJoin!.teacherName : '';
  Batch? myBatch;
  final PriceList prices;

  AppUser? user;
  Entitlements entitlements = Entitlements(const []);
  bool loaded = false;

  /// The bottom tab the home screen shows (0 = first tab).
  int homeTab = 0;

  void showTab(int i) {
    homeTab = i;
    notifyListeners();
  }

  /// Profile is the last tab: after four for trainees, three for instructors.
  void showProfile() => showTab(user?.role == Role.trainee ? 4 : 3);

  /// Products waiting at checkout. Not saved between app starts.
  final List<Product> cart = [];

  int get cartTotal => cart.fold(0, (s, p) => s + prices.priceOf(p));

  /// Loads the Bunny video list: the copy inside the app, then the last
  /// downloaded copy, then the newest one from the internet.
  Future<void> loadVideoManifest() async {
    const key = 'video_manifest';
    final prefs = await SharedPreferences.getInstance();
    try {
      applyVideoManifest(await rootBundle.loadString('assets/videos.json'));
    } catch (_) {}
    final cached = prefs.getString(key);
    if (cached != null) applyVideoManifest(cached);
    notifyListeners();
    final fresh = await fetchText(videoManifestUrl);
    if (fresh != null && applyVideoManifest(fresh)) {
      await prefs.setString(key, fresh);
      notifyListeners();
    }
  }

  /// The lessons, labs and question files, downloaded when first needed.
  final OnlineContent online;

  /// Reads the list of online files, gets the question files of the person's
  /// trades, and then looks for newer ones.
  Future<void> openOnline() async {
    await online.open();
    _onlineChanged();
    if (await online.refresh()) _onlineChanged();
  }

  void _onlineChanged() {
    bankInfo
      ..clear()
      ..addAll({
        for (final MapEntry(:key, value: f) in online.files.entries)
          if (f.shown > 0) key.substring('tests-'.length): (f.shown, f.years),
      });
    notifyListeners();
    _loadMyBanks();
  }

  void _loadMyBanks() {
    for (final id in profile?.trades ?? const <String>[]) {
      loadBank(id);
    }
  }

  /// By question file: the fingerprint of the one in use.
  final _banks = <String, String>{};

  static const _sharedBank = 'employability';

  /// True when the questions of [tradeId], and the employability questions
  /// all trades share, are ready to use.
  bool bankReady(String tradeId) => [tradeId, _sharedBank].every(
    (t) => _banks.containsKey('tests-$t') || online.files['tests-$t'] == null,
  );

  /// Gets the questions of [tradeId] for the tests. False if they could not
  /// be downloaded.
  Future<bool> loadBank(String tradeId) async {
    final ok = await Future.wait([_bank(_sharedBank), _bank(tradeId)]);
    return !ok.contains(false);
  }

  Future<bool> _bank(String tradeId) async {
    final name = 'tests-$tradeId';
    final file = online.files[name];
    if (file == null || _banks[name] == file.sha) return true;
    final text = await online.load(name);
    // The files are large: read them off the main thread on phones.
    final bank = text == null ? null : await compute(QuestionBank.parse, text);
    if (bank == null) return _banks.containsKey(name);
    _banks[name] = file.sha;
    if (tradeId == _sharedBank) {
      employabilityBank = bank;
    } else {
      questionBanks[tradeId] = bank;
    }
    notifyListeners();
    return true;
  }

  /// True when Google Play has a newer version of the app.
  bool get updateReady =>
      !_updateLater && online.latestBuild > (K.build ?? 1 << 31);
  bool _updateLater = false;

  void updateLater() {
    _updateLater = true;
    notifyListeners();
  }

  static const _lessonsKey = 'lessons_done';

  /// Ticked lessons by lesson page, in the page's own ids.
  final Map<String, List> lessonsDone = {};

  Future<void> saveLessonsDone(String page, List done) async {
    lessonsDone[page] = done;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lessonsKey, jsonEncode(lessonsDone));
  }

  static Map<String, List> _readLists(Object? raw) {
    try {
      return (jsonDecode(raw as String) as Map).cast<String, List>();
    } catch (_) {
      return {};
    }
  }

  static const _bestKey = 'test_best';

  /// Best score (percent) by test id.
  final Map<String, int> bestScores = {};

  Future<void> saveScore(String testId, int percent) async {
    if ((bestScores[testId] ?? -1) >= percent) return;
    bestScores[testId] = percent;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_bestKey, jsonEncode(bestScores));
  }

  static const _openKey = 'test_open';
  static const _pastKey = 'test_past';
  static const _wrongKey = 'test_wrong';

  /// How many unfinished tests and past results are kept.
  static const _openMax = 3, _pastMax = 20;

  /// Tests left in the middle, as [Attempt.toJson], newest first.
  final List<Map> openTests = [];

  /// Finished tests, as [Result.toJson], newest first.
  final List<Map> pastTests = [];

  /// Ids of questions answered wrong and not yet right, newest first.
  final List<String> wrongQuestions = [];

  /// Keeps a running test, so that it can be continued after the app closes.
  /// Does not refresh the screens; see [refresh].
  Future<void> keepTest(Attempt a) async {
    openTests.removeWhere((t) => t['t'] == a.test.id);
    if (a.answered > 0) openTests.insert(0, a.toJson());
    if (openTests.length > _openMax) openTests.length = _openMax;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_openKey, jsonEncode(openTests));
  }

  /// Saves the score, the answers and the wrong questions of a test.
  Future<void> finishTest(Result r) async {
    openTests.removeWhere((t) => t['t'] == r.test.id);
    for (var i = 0; i < r.questions.length; i++) {
      if (r.chosen[i] == null) continue;
      final id = r.questions[i].id;
      wrongQuestions.remove(id);
      if (!r.isRight(i)) wrongQuestions.insert(0, id);
    }
    final practice = r.test.kind == TestKind.practice;
    if (!practice) {
      pastTests.insert(0, r.toJson());
      if (pastTests.length > _pastMax) pastTests.length = _pastMax;
    }
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_openKey, jsonEncode(openTests));
    await prefs.setString(_pastKey, jsonEncode(pastTests));
    await prefs.setStringList(_wrongKey, wrongQuestions);
    if (!practice) await saveScore(r.test.id, r.percent);
  }

  static List<Map> _readMaps(Object? raw) {
    try {
      return (jsonDecode(raw as String) as List).cast<Map>().toList();
    } catch (_) {
      return [];
    }
  }

  static const _labKey = 'lab_best';

  /// Best score (percent) of each lab task, by [Lab.scoreKey].
  final Map<String, int> labScores = {};

  Future<void> saveLabScore(String key, int score) async {
    if ((labScores[key] ?? -1) >= score) return;
    labScores[key] = score;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_labKey, jsonEncode(labScores));
  }

  int labTasksDone(Lab lab) => lab.tasks
      .where((t) => (labScores[lab.scoreKey(t)] ?? 0) >= labPass)
      .length;

  static const _yearKey = 'course_year';

  /// The course year a trainee is looking at, for two-year trades.
  int courseYear = 1;

  Future<void> setCourseYear(int y) async {
    courseYear = y;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_yearKey, y);
  }

  static Map<String, int> _readInts(String? raw) {
    if (raw == null) return {};
    try {
      return {
        for (final e in (jsonDecode(raw) as Map).entries)
          if (e.value is int) e.key as String: e.value as int,
      };
    } catch (_) {
      return {};
    }
  }

  static const _languageKey = 'menu_language';

  /// Menus and buttons in Marathi. Kept per phone, so that the login page
  /// has it too.
  bool marathiMenus = false;

  Future<void> setMarathiMenus(bool on) async {
    marathiMenus = on;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, on ? 'mr' : 'en');
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    marathiMenus = prefs.getString(_languageKey) == 'mr';
    final name = prefs.getString('user_name');
    final role = prefs.getString('user_role');
    final saved = prefs.getString(_profileKey);
    if (saved != null) {
      try {
        final p = Profile.fromJson(jsonDecode(saved) as Map);
        // Older test versions had no Google login: log in again.
        if (p.uid.isNotEmpty) _setProfile(p);
      } catch (_) {}
    } else if (name != null && role != null) {
      user = AppUser(
        name: name,
        phone: prefs.getString('user_phone') ?? '',
        role: Role.values.byName(role),
      );
    }
    await _readPersonal(prefs);
    await _loadClass(prefs);
    loaded = true;
    notifyListeners();
    unawaited(planReminders());
    _loadMyBanks();
    await refreshLinks();
  }

  static const _profileKey = 'profile_v1';

  /// Set while the online profile is older than the one on this phone.
  static const _profileDirtyKey = 'profile_unsaved';

  void _setProfile(Profile p) {
    profile = p;
    user = AppUser(name: p.fullName, phone: p.phone, role: p.role);
  }

  Future<void> _keepProfile(Profile p) async {
    _setProfile(p);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, jsonEncode(p.toJson()));
  }

  /// Opens the Google login. Gives the account chosen, or null if the person
  /// went back. Throws when there is no internet.
  Future<SignedIn?> chooseAccount() => accounts.identity.signIn();

  /// Logs in with a profile that is saved online.
  Future<void> signInWith(Profile p) async {
    final prefs = await SharedPreferences.getInstance();
    await _keepProfile(p);
    await _restorePersonal(prefs);
    await _loadClass(prefs);
    homeTab = 0;
    loginEnded = false;
    notifyListeners();
    unawaited(planReminders());
    _loadMyBanks();
    await refreshLinks();
  }

  /// Creates an account. Instructors get a class code.
  Future<void> signUp(Profile p) async => signInWith(await accounts.create(p));

  Future<void> setTrades(List<String> ids) async {
    if (profile != null) await editProfile(profile!.copyWith(trades: ids));
  }

  /// Saves changed details of the person logged in.
  Future<void> editProfile(Profile p) async {
    await _keepProfile(p);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_scoped(_profileDirtyKey), true);
    notifyListeners();
    _loadMyBanks();
    await _pushProfile(prefs);
  }

  /// Saves a changed profile online. Without internet it waits for the next
  /// [refreshLinks].
  Future<void> _pushProfile(SharedPreferences prefs) async {
    if (prefs.getBool(_scoped(_profileDirtyKey)) != true) return;
    try {
      await accounts.save(profile!);
      await prefs.remove(_scoped(_profileDirtyKey));
    } catch (_) {}
  }

  /// True when the last try to reach the online class failed, so what is
  /// shown may be old and changes are waiting on this phone.
  bool offline = false;

  /// True when Google has ended the login. The person can go on working, but
  /// nothing is saved online until [loginAgain].
  bool loginEnded = false;

  /// Notes why the online class could not be reached, and says it.
  String _problem(Object e) {
    if (e is! LoginEnded) return _noNet;
    loginEnded = true;
    notifyListeners();
    return 'Your Google login has ended. Please log in again.';
  }

  /// Opens the Google login again for the same account. Returns a problem to
  /// show, or null.
  Future<String?> loginAgain() async {
    final p = profile;
    if (p == null) return null;
    try {
      final who = await accounts.identity.signIn();
      if (who == null) return null;
      if (who.uid != p.uid) {
        await accounts.identity.signOut();
        return p.email.isEmpty
            ? 'Please choose the same Google account as before.'
            : 'Please choose ${p.email}. To use another account, log out '
                  'first.';
      }
    } catch (_) {
      return _noNet;
    }
    loginEnded = false;
    notifyListeners();
    await refreshLinks();
    return null;
  }

  /// Gets the latest: join requests and the register (instructor), or the
  /// link and own diary (trainee). Without internet, the last copy stays.
  /// Gives false if it could not be reached.
  Future<bool> refreshLinks() async {
    final p = profile;
    if (p == null) return true;
    final prefs = await SharedPreferences.getInstance();
    var ok = true;
    await _pushProfile(prefs);
    try {
      await _syncPersonal(prefs);
      if (p.role == Role.instructor) {
        final links = _links;
        final requests = await accounts.requestsFor(p.uid);
        if (profile?.uid != p.uid) return true; // logged out meanwhile
        joinRequests = requests;
        // Trainees who left the class or deleted their account.
        if (links == _links) {
          final linked = {
            for (final r in requests)
              if (r.status == JoinStatus.linked) r.trainee.uid,
          };
          if (_unlinkRows((t) => !linked.contains(t.uid))) {
            await _keepRegister(prefs);
          }
        }
        ok = await syncRegister();
      } else {
        final r = await accounts.myRequest(p);
        final b = r?.status == JoinStatus.linked
            ? await accounts.myBatch(p)
            : null;
        if (profile?.uid != p.uid) return true;
        // The instructor may have corrected their name since.
        final k = r == null ? null : await accounts.classByCode(r.code);
        if (profile?.uid != p.uid) return true;
        myJoin = k?.uid == r?.teacher ? r?.withTeacherName(k!.name) : r;
        myBatch = b;
        await _keepMyClass(prefs);
      }
      if (ok) loginEnded = false;
    } catch (e) {
      ok = false;
      if (profile?.uid == p.uid) _problem(e);
    }
    if (profile?.uid != p.uid) return true;
    offline = !ok;
    notifyListeners();
    return ok;
  }

  /// Counts links made here, to tell a list of requests that is older.
  int _links = 0;

  Future<void> _keepMyClass(SharedPreferences prefs) => prefs.setString(
    _scoped(_myClassKey),
    jsonEncode({'join': myJoin?.toJson(), 'batch': myBatch?.toJson()}),
  );

  /// Trainee: asks to join the class with [code]. Returns a problem to show,
  /// or null when the request was sent.
  Future<String?> requestJoin(String code) async {
    final p = profile;
    if (p == null) return 'Please log in again';
    final c = code.replaceAll(RegExp(r'\s'), '').toUpperCase();
    if (c.isEmpty) return 'Enter the class code from your instructor';
    try {
      final k = await accounts.classByCode(c);
      if (k == null) return 'No class has the code $c. Please check it.';
      await accounts.sendJoin(
        JoinRequest(
          code: c,
          teacher: k.uid,
          teacherName: k.name,
          trainee: p,
          sent: DateTime.now(),
        ),
        p,
      );
      await _keepProfile(p.copyWith(teacher: k.uid));
    } catch (e) {
      return _problem(e);
    }
    await refreshLinks();
    return null;
  }

  static const _noNet =
      'Could not reach the internet. Please check it and try again.';

  /// Trainee: takes back the request, or leaves the class. Returns a problem
  /// to show, or null.
  Future<String?> leaveClass() async {
    final p = profile;
    if (p == null || p.teacher.isEmpty) return null;
    try {
      await accounts.leave(p);
    } catch (e) {
      return _problem(e);
    }
    await _keepProfile(p.copyWith(teacher: ''));
    myJoin = null;
    myBatch = null;
    await _keepMyClass(await SharedPreferences.getInstance());
    notifyListeners();
    return null;
  }

  /// Instructor: links request [r] to [traineeId] of [batch], or adds the
  /// trainee to the batch as a new name when [traineeId] is null. Returns a
  /// problem to show, or null.
  Future<String?> linkRequest(
    JoinRequest r,
    Batch batch, {
    String? traineeId,
  }) async {
    final uid = r.trainee.uid;
    final id = traineeId ?? 't${DateTime.now().microsecondsSinceEpoch}';
    // Share from a copy first: without internet nothing changes here either.
    final after = Batch.fromJson(batch.toJson());
    if (traineeId == null) {
      after.addTrainee(
        Trainee(id: id, name: r.trainee.fullName.toUpperCase()),
        DateTime.now(),
      );
    }
    final i = after.trainees.indexWhere((t) => t.id == id);
    if (i < 0) return 'That name is no longer in the batch';
    after.trainees[i] = after.trainees[i].withUid(uid);
    try {
      await accounts.link(
        r.answered(JoinStatus.linked, batchId: batch.id, traineeId: id),
        after,
      );
    } on CloudConflict {
      await refreshLinks();
      return 'This trainee took the request back';
    } catch (e) {
      return _problem(e);
    }
    _links++;
    // One app account per register row, and one row per account.
    _unlinkRows((t) => t.uid == uid);
    if (traineeId == null) {
      batch.trainees.add(after.trainees[i]);
    } else {
      final k = batch.trainees.indexWhere((t) => t.id == id);
      if (k >= 0) batch.trainees[k] = batch.trainees[k].withUid(uid);
    }
    await saveRegister();
    await refreshLinks();
    return null;
  }

  bool _unlinkRows(bool Function(Trainee) test) {
    var any = false;
    for (final b in batches) {
      for (var k = 0; k < b.trainees.length; k++) {
        if (b.trainees[k].linked && test(b.trainees[k])) {
          b.trainees[k] = b.trainees[k].withUid('');
          any = true;
        }
      }
    }
    return any;
  }

  Future<String?> declineRequest(JoinRequest r) async {
    try {
      await accounts.decline(r);
    } on CloudConflict {
      // The trainee took it back already.
    } catch (e) {
      return _problem(e);
    }
    await refreshLinks();
    return null;
  }

  /// Instructor: stops sharing [t]'s attendance with their app account.
  Future<String?> unlink(Batch batch, Trainee t) async {
    final r = joinRequests.where((r) => r.trainee.uid == t.uid).firstOrNull;
    if (r != null) {
      final problem = await declineRequest(r);
      if (problem != null) return problem;
    }
    _unlinkRows((x) => x.uid == t.uid);
    await saveRegister();
    return null;
  }

  Future<void> signIn(String name, String phone, Role role) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', name);
    await prefs.setString('user_phone', phone);
    await prefs.setString('user_role', role.name);
    user = AppUser(name: name, phone: phone, role: role);
    notifyListeners();
  }

  /// Logs out. The register stays on this phone under its owner's account, so
  /// the next person to log in here does not see it.
  Future<void> signOut() async {
    _syncTimer?.cancel();
    if (profile?.role == Role.instructor) {
      // Without internet, changes wait here for the next login.
      await syncRegister().timeout(
        const Duration(seconds: 8),
        onTimeout: () => false,
      );
    }
    if (profile != null) {
      try {
        await _syncPersonal(await SharedPreferences.getInstance())
            .timeout(const Duration(seconds: 8));
      } catch (_) {}
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_name');
    await prefs.remove('user_phone');
    await prefs.remove('user_role');
    await _putAwayPersonal(prefs);
    await prefs.remove(_profileKey);
    profile = null;
    batches.clear();
    offline = false;
    loginEnded = false;
    joinRequests = [];
    myJoin = null;
    myBatch = null;
    try {
      await accounts.identity.signOut();
    } catch (_) {}
    user = null;
    remindAt = null;
    await planReminders();
    homeTab = 0;
    cart.clear();
    entitlements = Entitlements(const []);
    notifyListeners();
  }

  /// What belongs to the person and not to the phone: kept through log out,
  /// and copied online so it follows them to another phone. A feature that
  /// saves something of the person's adds its key here. (Purchases are only
  /// here while the test version unlocks without payment.)
  static const personalKeys = [
    PreviewStore._key,
    _videosKey,
    _bestKey,
    _openKey,
    _pastKey,
    _wrongKey,
    _labKey,
    _percentKey,
    _lastVideoKey,
    _posKey,
    _marksKey,
    _yearKey,
    _lessonsKey,
  ];

  /// Best results: the higher one is kept when two phones differ.
  static const _bestOf = {_bestKey, _labKey, _percentKey};

  static const _personalKey = 'personal';
  static const _personalSyncKey = 'personal_sync';

  static Map<String, Object> _snapshot(SharedPreferences prefs) => {
    for (final k in personalKeys)
      if (prefs.get(k) case final Object v) k: v,
  };

  static Future<void> _writeSnapshot(SharedPreferences prefs, Map m) async {
    for (final k in personalKeys) {
      switch (m[k]) {
        case final String s:
          await prefs.setString(k, s);
        case final int i:
          await prefs.setInt(k, i);
        case final List l:
          await prefs.setStringList(k, l.cast<String>());
        default:
          await prefs.remove(k);
      }
    }
  }

  /// [mine] over [theirs], with the best of both results and everything
  /// bought on either.
  static Map<String, Object> _mergePersonal(Map mine, Map theirs) {
    final out = <String, Object>{...theirs.cast(), ...mine.cast()};
    for (final k in _bestOf) {
      final a = _readInts(mine[k] as String?);
      final b = _readInts(theirs[k] as String?);
      if (a.isEmpty && b.isEmpty) continue;
      out[k] = jsonEncode({
        for (final id in {...a.keys, ...b.keys})
          id: max(a[id] ?? 0, b[id] ?? 0),
      });
    }
    final lessons = _readLists(theirs[_lessonsKey]);
    for (final MapEntry(:key, :value) in _readLists(
      mine[_lessonsKey],
    ).entries) {
      lessons[key] = {...?lessons[key], ...value}.toList();
    }
    if (lessons.isNotEmpty) out[_lessonsKey] = jsonEncode(lessons);
    final past = {
      for (final j in [
        ..._readMaps(theirs[_pastKey]),
        ..._readMaps(mine[_pastKey]),
      ])
        '${j['at']}': j,
    };
    if (past.isNotEmpty) {
      final newest = past.keys.toList()..sort((a, b) => b.compareTo(a));
      out[_pastKey] = jsonEncode([
        for (final k in newest.take(_pastMax)) past[k],
      ]);
    }
    final bought = {
      ...((mine[PreviewStore._key] as List?) ?? const []),
      ...((theirs[PreviewStore._key] as List?) ?? const []),
    };
    if (bought.isNotEmpty) out[PreviewStore._key] = bought.toList();
    return out;
  }

  static String _printOf(Map m) => sha1
      .convert(
        utf8.encode(
          jsonEncode([
            for (final k in personalKeys) [k, m[k]],
          ]),
        ),
      )
      .toString();

  /// Reads the person's data from this phone into the app.
  Future<void> _readPersonal(SharedPreferences prefs) async {
    courseYear = prefs.getInt(_yearKey) ?? 1;
    _lastVideo = prefs.getString(_lastVideoKey) ?? '';
    for (final (map, key) in [
      (bestScores, _bestKey),
      (labScores, _labKey),
      (videoPercents, _percentKey),
    ]) {
      map
        ..clear()
        ..addAll(_readInts(prefs.getString(key)));
    }
    lessonsDone
      ..clear()
      ..addAll(_readLists(prefs.getString(_lessonsKey)));
    openTests
      ..clear()
      ..addAll(_readMaps(prefs.getString(_openKey)));
    pastTests
      ..clear()
      ..addAll(_readMaps(prefs.getString(_pastKey)));
    wrongQuestions
      ..clear()
      ..addAll(prefs.getStringList(_wrongKey) ?? const []);
    videos.clear();
    videoPositions.clear();
    videoMarks.clear();
    entitlements = Entitlements(await store.load());
    try {
      final raw = jsonDecode(prefs.getString(_videosKey) ?? '[]');
      videos
        ..clear()
        ..addAll((raw as List).map(VideoLink.fromJson).whereType<VideoLink>());
    } catch (_) {}
    try {
      final raw = jsonDecode(prefs.getString(_posKey) ?? '{}') as Map;
      videoPositions
        ..clear()
        ..addAll({
          for (final e in raw.entries)
            if (e.value is int) e.key as String: e.value as int,
        });
      final marks = jsonDecode(prefs.getString(_marksKey) ?? '{}') as Map;
      videoMarks
        ..clear()
        ..addAll({
          for (final e in marks.entries)
            e.key as String: (e.value as List)
                .map(Chapter.fromJson)
                .whereType<Chapter>()
                .toList(),
        });
    } catch (_) {}
  }

  /// At login: what this person left on this phone. The first person to log
  /// in after an update keeps what the older version saved.
  Future<void> _restorePersonal(SharedPreferences prefs) async {
    final kept = prefs.getString(_scoped(_personalKey));
    if (kept != null) {
      try {
        await _writeSnapshot(prefs, jsonDecode(kept) as Map);
      } catch (_) {}
      await prefs.remove(_scoped(_personalKey));
    }
    await _readPersonal(prefs);
  }

  /// At log out: keeps the person's data under their account and clears it
  /// from the app, so the next person starts with their own.
  Future<void> _putAwayPersonal(SharedPreferences prefs) async {
    if (profile != null) {
      await prefs.setString(
        _scoped(_personalKey),
        jsonEncode(_snapshot(prefs)),
      );
    }
    await _writeSnapshot(prefs, const {});
    await _readPersonal(prefs);
  }

  /// Brings the person's data on this phone and the online copy together.
  Future<void> _syncPersonal(SharedPreferences prefs) async {
    final uid = profile!.uid;
    final online = await accounts.personal(uid);
    if (profile?.uid != uid) return;
    final mine = _snapshot(prefs);
    final now = _printOf(mine);
    // Not changed here since the last time: the online copy is the newer.
    final untouched = prefs.getString(_scoped(_personalSyncKey)) == now;
    final all = online == null
        ? mine
        : untouched
        ? online
        : _mergePersonal(mine, online);
    final print = _printOf(all);
    if (print != now) {
      await _writeSnapshot(prefs, all);
      await _readPersonal(prefs);
      notifyListeners();
    }
    if (online == null || _printOf(online) != print) {
      await accounts.savePersonal(uid, all);
    }
    if (profile?.uid != uid) return;
    await prefs.setString(_scoped(_personalSyncKey), print);
  }

  /// Deletes the account: everything kept online, then everything on this
  /// phone. Returns a problem to show, or null when all of it is gone.
  Future<String?> deleteAccount() async {
    _syncTimer?.cancel();
    final p = profile;
    if (p != null) {
      try {
        await _syncing;
        if (!await accounts.delete(p)) {
          return 'Nothing was deleted. To delete the account, log in to '
              'Google when it asks.';
        }
      } catch (_) {
        return 'Your account could not be deleted online. Please check the '
            'internet and try again.';
      }
      profile = null;
    }
    await signOut();
    // Only this person's data: others who use this phone keep theirs.
    final prefs = await SharedPreferences.getInstance();
    for (final k in prefs.getKeys()) {
      if (p == null || k.contains(p.uid)) await prefs.remove(k);
    }
    try {
      await documents.clear();
      await online.clear();
    } catch (_) {
      // Nothing was downloaded, or the folder cannot be reached.
    }
    try {
      await Documents.deleteOnlineId();
    } catch (_) {
      // Offline: the ID is removed by the 30-day clean-up instead.
    }
    notifyListeners();
    return null;
  }

  static const _registerKey = 'register_v1';
  static const _syncKey = 'register_sync';
  static const _sharedKey = 'register_shared';
  static const _myClassKey = 'my_class';
  static const _remindKey = 'remind_at';

  /// Class data is kept per account, as a phone may be shared.
  String _scoped(String key) =>
      profile == null ? key : '${key}_${profile!.uid}';

  /// The instructor's batches: trainees, attendance and diary. Kept on this
  /// phone, so it works without internet, and copied online by
  /// [syncRegister].
  final List<Batch> batches = [];

  /// By batch id: the online version this phone last matched, and a
  /// fingerprint of what it was. A batch that differs from it was changed
  /// here since.
  Map<String, (String, String)> _synced = {};

  /// By linked trainee's account: a fingerprint of what was last shared.
  Map<String, String> _shared = {};

  static String _print(Batch b) =>
      sha1.convert(utf8.encode(jsonEncode(b.toJson()))).toString();

  /// When to remind the instructor on a day whose attendance is not marked,
  /// in minutes after midnight. Null: no reminder. Kept per phone, because
  /// each phone must allow notifications itself.
  int? remindAt;

  Future<void> setRemindAt(int? minutes) async {
    remindAt = minutes;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    if (minutes == null) {
      await prefs.remove(_scoped(_remindKey));
    } else {
      await prefs.setInt(_scoped(_remindKey), minutes);
    }
    await planReminders();
  }

  /// The coming days that need a reminder, as far as the register knows:
  /// a working day, the instructor not on leave, and a class not marked.
  List<DateTime> reminderTimes(DateTime now, {int days = 30}) {
    final at = remindAt;
    if (at == null || user?.role != Role.instructor) return const [];
    return [
      for (var i = 0; i < days; i++)
        if (DateTime(now.year, now.month, now.day + i) case final d
            when batches.any(
              (b) =>
                  b.trainees.isNotEmpty &&
                  !d.isBefore(b.start) &&
                  b.kindOf(d) == DayKind.working &&
                  !b.statusOf(d).away &&
                  !b.isMarked(d),
            ))
          if (DateTime(d.year, d.month, d.day, at ~/ 60, at % 60) case final t
              when t.isAfter(now))
            t,
    ];
  }

  String? _planned;

  /// Gives the phone the reminders for the coming days, if they changed.
  /// Runs when the app opens and when it is put away.
  Future<void> planReminders() async {
    if (reminders == null) return;
    final times = reminderTimes(DateTime.now());
    if ('$times' == _planned) return;
    try {
      await reminders!.plan(times);
      _planned = '$times';
    } catch (_) {
      // No reminder is better than an app that stops here.
    }
  }

  /// Reads what this phone keeps of the class for the person logged in.
  Future<void> _loadClass(SharedPreferences prefs) async {
    remindAt = prefs.getInt(_scoped(_remindKey));
    batches.clear();
    _synced = {};
    _shared = {};
    joinRequests = [];
    myJoin = null;
    myBatch = null;
    if (user?.role == Role.trainee) {
      try {
        final j = jsonDecode(prefs.getString(_scoped(_myClassKey)) ?? '{}');
        if (j['join'] case final Map x) myJoin = JoinRequest.fromJson(x);
        if (j['batch'] case final Map x) myBatch = Batch.fromJson(x);
      } catch (_) {}
      return;
    }
    // A register made before Google login goes to the first instructor who
    // logs in on this phone.
    final old = prefs.getString(_registerKey);
    if (profile != null && old != null) {
      if (!prefs.containsKey(_scoped(_registerKey))) {
        await prefs.setString(_scoped(_registerKey), old);
      }
      await prefs.remove(_registerKey);
    }
    final raw = prefs.getString(_scoped(_registerKey));
    var allRead = true;
    if (raw != null) {
      try {
        for (final b in jsonDecode(raw) as List) {
          try {
            batches.add(Batch.fromJson(b as Map));
          } catch (_) {
            allRead = false;
          }
        }
      } catch (_) {
        allRead = false;
      }
      // The next save would replace what could not be read.
      if (!allRead) {
        await prefs.setString('${_scoped(_registerKey)}_unreadable', raw);
      }
    }
    // Without its sync notes, a batch missing here is fetched again and not
    // taken for one that was deleted.
    if (!allRead) return;
    try {
      final j = jsonDecode(prefs.getString(_scoped(_syncKey)) ?? '{}') as Map;
      _synced = {
        for (final e in j.entries)
          e.key as String: (
            (e.value as List)[0] as String,
            (e.value as List)[1] as String,
          ),
      };
      final s = jsonDecode(prefs.getString(_scoped(_sharedKey)) ?? '{}') as Map;
      _shared = s.cast<String, String>();
    } catch (_) {}
  }

  Future<void> _keepRegister(SharedPreferences prefs) => prefs.setString(
    _scoped(_registerKey),
    jsonEncode([for (final b in batches) b.toJson()]),
  );

  Future<void> _keepSync(SharedPreferences prefs) async {
    await prefs.setString(
      _scoped(_syncKey),
      jsonEncode({
        for (final e in _synced.entries) e.key: [e.value.$1, e.value.$2],
      }),
    );
    await prefs.setString(_scoped(_sharedKey), jsonEncode(_shared));
  }

  /// How long to wait after a change before saving it online, so that
  /// marking a whole class is one save.
  final Duration syncDelay;
  Timer? _syncTimer;

  /// Saves the register after any change and refreshes the screens.
  Future<void> saveRegister() async {
    notifyListeners();
    await _keepRegister(await SharedPreferences.getInstance());
    if (profile?.role != Role.instructor) return;
    _syncTimer?.cancel();
    _syncTimer = Timer(syncDelay, () async {
      final ok = await syncRegister();
      if (offline == ok) {
        offline = !ok;
        notifyListeners();
      }
    });
  }

  /// Saves waiting changes now, when the app is put away.
  Future<void> flush() async {
    await planReminders();
    if (profile != null) {
      try {
        await _syncPersonal(await SharedPreferences.getInstance());
      } catch (_) {}
    }
    if (!(_syncTimer?.isActive ?? false)) return;
    _syncTimer!.cancel();
    await syncRegister();
  }

  Future<bool>? _syncing;

  /// Brings the register on this phone and the online copy together, then
  /// gives every linked trainee their own part. Works across an instructor's
  /// phone and laptop. Gives false when it could not finish; the next change
  /// or refresh tries again.
  Future<bool> syncRegister() async {
    // One at a time; a change made meanwhile needs a run of its own.
    while (_syncing != null) {
      await _syncing;
    }
    if (profile?.role != Role.instructor) return true;
    final run = _syncing = _sync(profile!.uid);
    try {
      return await run;
    } finally {
      _syncing = null;
    }
  }

  Future<bool> _sync(String uid, {bool again = true}) async {
    final prefs = await SharedPreferences.getInstance();
    var changed = false;
    bool gone() => profile?.uid != uid;
    try {
      final online = await accounts.register(uid);
      if (gone()) return true;
      for (final (theirs, version) in online) {
        final mine = batches.where((b) => b.id == theirs.id).firstOrNull;
        final last = _synced[theirs.id];
        if (mine == null) {
          if (last != null) {
            // Deleted here since.
            await accounts.deleteBatch(uid, theirs.id);
            _synced.remove(theirs.id);
          } else {
            batches.add(theirs);
            _synced[theirs.id] = (version, _print(theirs));
            changed = true;
          }
        } else if (last == null || last.$1 != version) {
          if (last != null && _print(mine) == last.$2) {
            mine.copyFrom(theirs);
          } else {
            mine.mergeMissing(theirs);
          }
          _synced[theirs.id] = (version, _print(theirs));
          changed = true;
        }
      }
      if (gone()) return true;
      final ids = {for (final (b, _) in online) b.id};
      for (final b in batches.toList()) {
        final last = _synced[b.id];
        if (!ids.contains(b.id) && last != null) {
          _synced.remove(b.id);
          if (_print(b) == last.$2) {
            // Deleted on another device, and not touched here since.
            batches.remove(b);
            changed = true;
          }
        }
      }
      _synced.removeWhere((id, _) => !batches.any((b) => b.id == id));

      for (final b in batches.toList()) {
        final last = _synced[b.id];
        final now = _print(b);
        if (last != null && last.$2 == now) continue;
        // Print what is sent: it may be edited again while it is on its way.
        final v = await accounts.saveBatch(uid, b, last?.$1 ?? '');
        if (gone()) return true;
        _synced[b.id] = (v, now);
      }

      final share = <String, Batch?>{};
      final prints = <String, String>{};
      for (final b in batches) {
        for (final t in b.trainees) {
          if (!t.linked) continue;
          final part = b.forTrainee(t.id);
          prints[t.uid] = _print(part);
          if (_shared[t.uid] != prints[t.uid]) share[t.uid] = part;
        }
      }
      for (final u in _shared.keys) {
        if (!prints.containsKey(u)) share[u] = null;
      }
      await accounts.share(uid, share);
      if (gone()) return true;
      _shared = prints;
      return true;
    } on CloudConflict {
      // Another device saved in between: read it and go again, once.
      return again && !gone() && await _sync(uid, again: false);
    } catch (e) {
      if (!gone()) _problem(e);
      return false;
    } finally {
      if (!gone()) {
        if (changed) {
          await _keepRegister(prefs);
          notifyListeners();
        }
        await _keepSync(prefs);
      }
    }
  }

  Future<void> addBatch(Batch b) async {
    batches.add(b);
    await saveRegister();
  }

  /// Deletes [b] with its attendance and diary, on every device, and ends
  /// the link of its trainees. Returns a problem to show, or null.
  Future<String?> removeBatch(Batch b) async {
    for (final t in b.trainees.where((t) => t.linked).toList()) {
      if (await unlink(b, t) case final problem?) return problem;
    }
    batches.remove(b);
    await saveRegister();
    return null;
  }

  static const _videosKey = 'my_videos';

  /// YouTube videos the instructor saved to show in class.
  final List<VideoLink> videos = [];

  Future<void> _saveVideos() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _videosKey,
      jsonEncode(videos.map((v) => v.toJson()).toList()),
    );
  }

  Future<void> addVideo(VideoLink v) async {
    videos.insert(0, v);
    notifyListeners();
    await _saveVideos();
  }

  Future<void> removeVideo(VideoLink v) async {
    videos.remove(v);
    notifyListeners();
    await _saveVideos();
  }

  static const _percentKey = 'video_percent';
  static const _lastVideoKey = 'video_last';

  /// How far each video has been watched, 0 to 100, by video id. It never
  /// goes down, so watching again does not lose a finished video.
  final Map<String, int> videoPercents = {};

  int watchedPercent(String id) => videoPercents[id] ?? 0;
  bool isWatched(String id) => watchedPercent(id) == 100;

  /// The video opened most recently, to continue from the home screen.
  String get lastVideo => _lastVideo;
  String _lastVideo = '';
  set lastVideo(String id) {
    if (id == _lastVideo) return;
    _lastVideo = id;
    SharedPreferences.getInstance().then((p) => p.setString(_lastVideoKey, id));
  }

  /// Called while a video plays. The last few percent (end titles) count as
  /// finished. Does not refresh the screens; see [refresh].
  void watched(String id, int seconds, int duration) {
    if (duration <= 0) return;
    var p = (seconds * 100 / duration).floor().clamp(0, 100);
    if (p >= 95) p = 100;
    if (p <= watchedPercent(id)) return;
    videoPercents[id] = p;
    SharedPreferences.getInstance().then(
      (s) => s.setString(_percentKey, jsonEncode(videoPercents)),
    );
  }

  /// Redraws the screens, after coming back from a video.
  void refresh() => notifyListeners();

  static const _posKey = 'video_positions';
  static const _marksKey = 'video_marks';

  /// Where each video was left, in seconds, by YouTube id.
  final Map<String, int> videoPositions = {};

  /// Timestamps the instructor added while watching, by YouTube id.
  final Map<String, List<Chapter>> videoMarks = {};

  int positionOf(String youtubeId) => videoPositions[youtubeId] ?? 0;

  /// Remembers where [youtubeId] was left. Does not refresh the screens.
  Future<void> savePosition(String youtubeId, int seconds) async {
    if (videoPositions[youtubeId] == seconds) return;
    videoPositions[youtubeId] = seconds;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_posKey, jsonEncode(videoPositions));
  }

  List<Chapter> marksOf(String youtubeId) => videoMarks[youtubeId] ?? const [];

  Future<void> _saveMarks() async {
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _marksKey,
      jsonEncode({
        for (final e in videoMarks.entries)
          e.key: [for (final c in e.value) c.toJson()],
      }),
    );
  }

  Future<void> addMark(String youtubeId, Chapter c) async {
    final list = [...marksOf(youtubeId), c]
      ..sort((a, b) => a.seconds.compareTo(b.seconds));
    videoMarks[youtubeId] = list;
    await _saveMarks();
  }

  Future<void> removeMark(String youtubeId, Chapter c) async {
    videoMarks[youtubeId] = [...marksOf(youtubeId)]..remove(c);
    await _saveMarks();
  }

  /// True when buying the cart would give everything in [p] that is not
  /// owned yet.
  bool inCart(Product p) =>
      cart.isNotEmpty &&
      Entitlements([...entitlements.owned, ...cart]).covers(p);

  /// What [p] costs this person: a year they already own is not charged again.
  int priceFor(Product p) =>
      entitlements.toPay([p]).fold(0, (s, x) => s + prices.priceOf(x));

  void _setCart(Iterable<Product> items) {
    final next = entitlements.toPay(items);
    cart
      ..clear()
      ..addAll(next);
    notifyListeners();
  }

  /// Adds [p] to the cart, leaving out what is owned or already in it.
  void addToCart(Product p) => _setCart([...cart, p]);

  /// Takes [p] out of the cart, also when its two years were put together.
  void removeFromCart(Product p) => _setCart([
    for (final c in cart)
      for (final y in c.scope.years)
        if (c.forScope(y == 1 ? YearScope.year1 : YearScope.year2) case final x
            when !(x.tradeId == p.tradeId &&
                x.module == p.module &&
                p.scope.years.contains(y)))
          x,
  ]);

  /// Pays for everything in the cart. Returns the order, or null if the
  /// payment did not go through.
  Future<Order?> checkout() async {
    if (cart.isEmpty) return null;
    final items = List<Product>.of(cart);
    final total = cartTotal;
    if (!await store.buy(items)) return null;
    entitlements = Entitlements({...entitlements.owned, ...items});
    cart.clear();
    notifyListeners();
    final n = Random().nextInt(90000) + 10000;
    return Order(id: 'KY-$n', items: items, total: total, date: DateTime.now());
  }
}

/// Gives every screen access to [AppState] and rebuilds them when it changes.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  /// Like [of], without rebuilding when it changes: for event handlers.
  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

String rupees(int n) {
  final s = n.toString();
  if (s.length <= 3) return '₹$s';
  // Indian grouping: 1,499 / 12,499 / 1,24,999
  final last3 = s.substring(s.length - 3);
  var rest = s.substring(0, s.length - 3);
  final groups = <String>[];
  while (rest.length > 2) {
    groups.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) groups.insert(0, rest);
  return '₹${groups.join(',')},$last3';
}
