import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/catalog.dart';
import '../models/entitlements.dart';

enum Role { instructor, trainee }

class AppUser {
  const AppUser({required this.name, required this.phone, required this.role});
  final String name;
  final String phone;
  final Role role;
}

/// Where purchases come from. The preview uses [PreviewStore], which unlocks
/// without payment. The Play Store build will use Google Play Billing.
abstract class PurchaseStore {
  Future<Set<Product>> load();
  Future<bool> buy(Product p);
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
  Future<bool> buy(Product p) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key) ?? [];
    await prefs.setStringList(_key, {...list, p.playId}.toList());
    return true;
  }

  @override
  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}

/// App-wide state: who is signed in and what they own.
class AppState extends ChangeNotifier {
  AppState({PurchaseStore? store, this.prices = const PriceList()})
    : store = store ?? PreviewStore();

  final PurchaseStore store;
  final PriceList prices;

  AppUser? user;
  Entitlements entitlements = Entitlements(const []);
  bool loaded = false;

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
    await store.clear();
    user = null;
    entitlements = Entitlements(const []);
    notifyListeners();
  }

  Future<bool> buy(Product p) async {
    final ok = await store.buy(p);
    if (ok) {
      entitlements = Entitlements({...entitlements.owned, p});
      notifyListeners();
    }
    return ok;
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
