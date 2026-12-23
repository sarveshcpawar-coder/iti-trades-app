import 'dart:convert';
import 'dart:math';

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
import '../services/fetch_text.dart';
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
    AccountService? accounts,
    Documents? documents,
    this.prices = const PriceList(),
  }) : store = store ?? PreviewStore(),
       accounts = accounts ?? PreviewAccounts(),
       documents = documents ?? Documents();

  final PurchaseStore store;
  final AccountService accounts;

  /// The PDFs, downloaded when first opened.
  final Documents documents;

  /// Sign-up details of the person using the app. Null for the older test
  /// sign-in, which only had a name and a number.
  Profile? profile;

  /// True right after the first login, until a trade is chosen.
  bool get needsTrade => profile != null && profile!.trades.isEmpty;

  /// Instructors: trainees asking to join their class.
  List<JoinRequest> joinRequests = [];

  /// Trainees: their latest join request, and the batch once linked.
  JoinRequest? myJoin;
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

  /// Loads each trade's question file (`assets/tests/<trade>.json`) and the
  /// best scores. Trades without a file simply have no tests.
  Future<void> loadQuestionBanks() async {
    final prefs = await SharedPreferences.getInstance();
    final best = prefs.getString(_bestKey);
    if (best != null) {
      try {
        bestScores.addAll({
          for (final e in (jsonDecode(best) as Map).entries)
            if (e.value is int) e.key as String: e.value as int,
        });
      } catch (_) {}
    }
    for (final t in trades) {
      // Copies downloaded by older versions, which would hide the new files.
      await prefs.remove('tests_${t.id}');
      try {
        final text = await rootBundle.loadString(
          'assets/tests/${t.id}.json',
          cache: false,
        );
        // The files are large: read them off the main thread on phones.
        final bank = await compute(QuestionBank.parse, text);
        if (bank != null) questionBanks[bank.tradeId] = bank;
        notifyListeners();
      } catch (_) {}
    }
    notifyListeners();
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

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    courseYear = prefs.getInt(_yearKey) ?? 1;
    _lastVideo = prefs.getString(_lastVideoKey) ?? '';
    labScores.addAll(_readInts(prefs.getString(_labKey)));
    videoPercents.addAll(_readInts(prefs.getString(_percentKey)));
    final name = prefs.getString('user_name');
    final role = prefs.getString('user_role');
    final saved = prefs.getString(_profileKey);
    if (saved != null) {
      try {
        _setProfile(Profile.fromJson(jsonDecode(saved) as Map));
      } catch (_) {}
    } else if (name != null && role != null) {
      user = AppUser(
        name: name,
        phone: prefs.getString('user_phone') ?? '',
        role: Role.values.byName(role),
      );
    }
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
    try {
      final raw = jsonDecode(prefs.getString(_registerKey) ?? '[]');
      batches
        ..clear()
        ..addAll([for (final b in raw as List) Batch.fromJson(b as Map)]);
    } catch (_) {}
    loaded = true;
    notifyListeners();
    await refreshLinks();
  }

  static const _profileKey = 'profile_v1';

  void _setProfile(Profile p) {
    profile = p;
    user = AppUser(name: p.fullName, phone: p.phone, role: p.role);
  }

  Future<void> _saveProfile(Profile p) async {
    _setProfile(p);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, jsonEncode(p.toJson()));
    await accounts.save(p);
  }

  /// Logs in with an account that passed the OTP check.
  Future<void> signInWith(Profile p) async {
    await _saveProfile(p);
    homeTab = 0;
    notifyListeners();
    await refreshLinks();
  }

  /// Creates an account. Instructors get a class code.
  Future<void> signUp(Profile p) async {
    var code = '';
    if (p.role == Role.instructor) {
      do {
        code = newClassCode();
      } while (await accounts.instructorByCode(code) != null);
    }
    await signInWith(
      Profile(
        role: p.role,
        first: p.first,
        middle: p.middle,
        last: p.last,
        nameMr: p.nameMr,
        iti: p.iti,
        dob: p.dob,
        phone: p.phone,
        email: p.email,
        trades: p.trades,
        code: code,
      ),
    );
  }

  Future<void> setTrades(List<String> ids) async {
    if (profile == null) return;
    await _saveProfile(profile!.copyWith(trades: ids));
    notifyListeners();
  }

  /// Reloads join requests (instructor) or the trainee's link and batch.
  Future<void> refreshLinks() async {
    final p = profile;
    if (p == null) return;
    if (p.role == Role.instructor) {
      joinRequests = await accounts.requestsFor(p.code);
    } else {
      myJoin = await accounts.requestBy(p.phone);
      myBatch = myJoin == null ? null : await accounts.batchFor(myJoin!);
    }
    notifyListeners();
  }

  /// Trainee: the name of the instructor they are linked to, or ''.
  Future<String> instructorName() async {
    final j = myJoin;
    if (j == null || j.status != JoinStatus.linked) return '';
    return (await accounts.instructorByCode(j.code))?.fullName ?? '';
  }

  /// Trainee: asks to join the class with [code]. Returns a problem to show,
  /// or null when the request was sent.
  Future<String?> requestJoin(String code) async {
    final p = profile;
    if (p == null) return 'Please sign in again';
    final c = code.trim().toUpperCase();
    if (c.isEmpty) return 'Enter the class code from your instructor';
    final teacher = await accounts.instructorByCode(c);
    if (teacher == null) return 'No class has the code $c. Please check it.';
    await accounts.sendJoin(
      JoinRequest(code: c, trainee: p, sent: DateTime.now()),
    );
    await refreshLinks();
    return null;
  }

  /// Instructor: links request [r] to [traineeId] of [batch], or adds the
  /// trainee to the batch as a new name when [traineeId] is null.
  Future<void> linkRequest(
    JoinRequest r,
    Batch batch, {
    String? traineeId,
  }) async {
    var id = traineeId;
    if (id == null) {
      id = 't${DateTime.now().microsecondsSinceEpoch}';
      batch.trainees.add(
        Trainee(id: id, name: r.trainee.fullName.toUpperCase()),
      );
    }
    final i = batch.trainees.indexWhere((t) => t.id == id);
    // One app account per register row, and one row per account.
    for (final b in batches) {
      for (var k = 0; k < b.trainees.length; k++) {
        if (b.trainees[k].phone == r.trainee.phone) {
          b.trainees[k] = b.trainees[k].withPhone('');
        }
      }
    }
    batch.trainees[i] = batch.trainees[i].withPhone(r.trainee.phone);
    r
      ..status = JoinStatus.linked
      ..batchId = batch.id
      ..traineeId = id;
    await saveRegister();
    await accounts.updateRequest(r);
    await refreshLinks();
  }

  Future<void> declineRequest(JoinRequest r) async {
    r.status = JoinStatus.declined;
    await accounts.updateRequest(r);
    await refreshLinks();
  }

  /// Instructor: stops sharing [t]'s attendance with their app account.
  Future<void> unlink(Batch batch, Trainee t) async {
    final i = batch.trainees.indexWhere((x) => x.id == t.id);
    if (i < 0) return;
    batch.trainees[i] = t.withPhone('');
    for (final r in joinRequests) {
      if (r.trainee.phone == t.phone && r.status == JoinStatus.linked) {
        r.status = JoinStatus.declined;
        await accounts.updateRequest(r);
      }
    }
    await saveRegister();
    await refreshLinks();
  }

  Future<void> signIn(String name, String phone, Role role) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', name);
    await prefs.setString('user_phone', phone);
    await prefs.setString('user_role', role.name);
    user = AppUser(name: name, phone: phone, role: role);
    notifyListeners();
  }

  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_name');
    await prefs.remove('user_phone');
    await prefs.remove('user_role');
    await prefs.remove(_profileKey);
    profile = null;
    joinRequests = [];
    myJoin = null;
    myBatch = null;
    await prefs.remove(_videosKey);
    videos.clear();
    await store.clear();
    user = null;
    homeTab = 0;
    cart.clear();
    entitlements = Entitlements(const []);
    notifyListeners();
  }

  static const _registerKey = 'register_v1';

  /// Deletes the account: everything this app saved on this phone (profile,
  /// purchases unlocked in the test version, register, videos, test scores).
  /// Accounts are not stored online yet, so nothing is left anywhere else.
  Future<void> deleteAccount() async {
    await signOut();
    batches.clear();
    bestScores.clear();
    labScores.clear();
    videoPercents.clear();
    videoPositions.clear();
    videoMarks.clear();
    _lastVideo = '';
    courseYear = 1;
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    try {
      await documents.clear();
    } catch (_) {
      // Nothing was downloaded, or the folder cannot be reached.
    }
    try {
      await Documents.deleteOnlineId();
    } catch (_) {
      // Offline: the ID is removed by the 30-day clean-up instead.
    }
    notifyListeners();
  }

  /// The instructor's batches: trainees, attendance and diary. Kept on this
  /// device for now; the online version will sync it to trainees.
  final List<Batch> batches = [];

  /// Saves the register after any change and refreshes the screens.
  Future<void> saveRegister() async {
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _registerKey,
      jsonEncode([for (final b in batches) b.toJson()]),
    );
  }

  Future<void> addBatch(Batch b) async {
    batches.add(b);
    await saveRegister();
  }

  Future<void> removeBatch(Batch b) async {
    batches.remove(b);
    await saveRegister();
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
