import 'package:material_ui/material_ui.dart';

import 'screens/instructor_home.dart';
import 'screens/sign_in_screen.dart';
import 'screens/trainee_home.dart';
import 'state/app_state.dart';

void main() {
  final state = AppState();
  state.load();
  runApp(ItiTradesApp(state: state));
}

const pipeBlue = Color(0xFF0D4A73);
const copper = Color(0xFFE07B1A);

class ItiTradesApp extends StatelessWidget {
  const ItiTradesApp({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: MaterialApp(
        title: 'ITI Trades',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          fontFamily: 'Mukta',
          colorScheme: ColorScheme.fromSeed(
            seedColor: pipeBlue,
            primary: pipeBlue,
            secondary: copper,
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: pipeBlue,
            foregroundColor: Colors.white,
          ),
        ),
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
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final user = app.user;
    if (user == null) return const SignInScreen();
    return user.role == Role.instructor
        ? const InstructorHome()
        : const TraineeHome();
  }
}
