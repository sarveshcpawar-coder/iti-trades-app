import 'dart:convert';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/catalog.dart';
import '../models/entitlements.dart';
import '../models/register.dart';
import '../models/videos.dart';

enum Role { instructor, trainee }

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
  AppState({PurchaseStore? store, this.prices = const PriceList()})
    : store = store ?? PreviewStore();

  final PurchaseStore store;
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

  /// Products waiting at checkout. Not saved between app starts.
  final List<Product> cart = [];

  int get cartTotal => cart.fold(0, (s, p) => s + prices.priceOf(p));

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('user_name');
    final role = prefs.getString('user_role');
    if (name != null && role != null) {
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

  bool inCart(Product p) => cart.contains(p);

  /// Adds [p] to the cart. A Jumbo replaces that trade's single modules in
  /// the cart, and a single module is not added if a Jumbo already covers it.
  void addToCart(Product p) {
    if (cart.contains(p) || entitlements.covers(p)) return;
    if (p.isJumbo) {
      cart.removeWhere((c) => c.tradeId == p.tradeId);
    } else if (cart.any(
      (c) =>
          c.isJumbo &&
          c.tradeId == p.tradeId &&
          p.scope.years.every(c.scope.years.contains),
    )) {
      return;
    }
    cart.add(p);
    notifyListeners();
  }

  void removeFromCart(Product p) {
    cart.remove(p);
    notifyListeners();
  }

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
