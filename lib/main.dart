import 'package:material_ui/material_ui.dart';

import 'screens/account/trade_picker.dart';
import 'screens/home_shell.dart';
import 'screens/welcome_screen.dart';
import 'state/app_state.dart';
import 'theme.dart';
import 'widgets/fullscreen.dart';

void main() {
  // The loaders below read bundled files, which needs the binding.
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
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
          return child!;
        },
        home: const _Root(),
      ),
    );
  }
}

class _Root extends StatelessWidget {
  const _Root();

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
