import 'package:material_ui/material_ui.dart' hide Text;

import 'firebase_options.dart';
import 'l10n/tr.dart';
import 'screens/account/trade_picker.dart';
import 'screens/home_shell.dart';
import 'screens/welcome_screen.dart';
import 'services/cloud_store.dart';
import 'services/crash_reports.dart';
import 'services/identity.dart';
import 'services/reminders.dart';
import 'state/accounts.dart';
import 'state/app_state.dart';
import 'theme.dart';
import 'widgets/fullscreen.dart';

void main() {
  // The loaders below read bundled files, which needs the binding.
  WidgetsFlutterBinding.ensureInitialized();
  startCrashReports();
  // `--dart-define=PREVIEW=true`: try the app without logging in to Google.
  // Everything then stays in memory.
  final identity = GoogleIdentity();
  final state = AppState(
    reminders: PhoneReminders.orNone,
    accounts: const bool.fromEnvironment('PREVIEW')
        ? null
        : Accounts(
            identity: identity,
            store: FirestoreStore(
              projectId: DefaultFirebaseOptions.currentPlatform.projectId,
              token: identity.token,
            ),
          ),
  );
  state.load();
  state.loadVideoManifest();
  state.loadQuestionBanks();
  runApp(KaushalyaApp(state: state));
}

class KaushalyaApp extends StatelessWidget {
  const KaushalyaApp({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: MaterialApp(
        title: K.name,
        debugShowCheckedModeBanner: false,
        theme: K.theme(),
        builder: (context, child) {
          final side = MediaQuery.sizeOf(context).shortestSide;
          if (side > 0) keepUpright(phone: side < 600);
          return MenuLanguage(
            marathi: AppScope.of(context).marathiMenus,
            child: child!,
          );
        },
        home: const _Root(),
      ),
    );
  }
}

class _Root extends StatefulWidget {
  const _Root();

  @override
  State<_Root> createState() => _RootState();
}

class _RootState extends State<_Root> {
  /// Coming back to the app fetches what changed; leaving it saves what is
  /// still waiting.
  late final AppLifecycleListener _life;

  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(
      onResume: () => AppScope.read(context).refreshLinks(),
      onHide: () => AppScope.read(context).flush(),
    );
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    if (!app.loaded) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: K.green)),
      );
    }
    final user = app.user;
    if (user == null) return const WelcomeScreen();
    if (app.needsTrade) return const TradePickerScreen(firstTime: true);
    return HomeShell(role: user.role);
  }
}
