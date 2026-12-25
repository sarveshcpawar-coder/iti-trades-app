import 'package:material_ui/material_ui.dart' hide Text;

import '../l10n/tr.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'account/sign_up_screen.dart';
import 'help_screens.dart' show openPrivacyPolicy;

/// First screen: one button for logging in and for a new account.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool _busy = false;
  String? _error;

  /// Logs in, or goes on to the details form the first time.
  Future<void> _google() async {
    final app = AppScope.of(context);
    final nav = Navigator.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final who = await app.chooseAccount();
      final known = who == null ? null : await app.accounts.find(who.uid);
      if (known != null) {
        await app.signInWith(known);
      } else if (who != null) {
        nav.push(
          MaterialPageRoute<void>(builder: (_) => SignUpScreen(who: who)),
        );
      }
    } catch (e) {
      debugPrint('Google login: $e');
      _error = 'Login did not work. Please check the internet and try again.';
    }
    if (mounted) setState(() => _busy = false);
  }

  List<Widget> _pitch(BuildContext context) => [
    Text(
      'Learn, practise and teach your ITI trade',
      textAlign: TextAlign.center,
      style: const TextStyle(color: K.muted, fontSize: 16),
    ),
    const SizedBox(height: 26),
    InkBox(
      key: const Key('google'),
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 16),
      onTap: _busy ? null : _google,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CustomPaint(size: Size(24, 24), painter: _GooglePainter()),
          const SizedBox(width: 12),
          Text(
            _busy ? 'Please wait…' : 'Continue with Google',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    ),
    if (_error != null) ...[
      const SizedBox(height: 10),
      Text(
        _error!,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Color(0xFFC62828),
          fontWeight: FontWeight.w600,
        ),
      ),
    ],
    const SizedBox(height: 12),
    const Text(
      'Your classes, scores and purchases stay safe in your account. Log in '
      'on any phone to get them back.',
      textAlign: TextAlign.center,
      style: TextStyle(color: K.muted, fontSize: 13),
    ),
    const SizedBox(height: 14),
    Center(
      child: TextButton(
        key: const Key('privacyPolicy'),
        onPressed: () => openPrivacyPolicy(context),
        child: const Text(
          'Privacy policy',
          style: TextStyle(
            color: K.muted,
            decoration: TextDecoration.underline,
          ),
        ),
      ),
    ),
    const SizedBox(height: 28),
    const Text(
      K.notGovt,
      textAlign: TextAlign.center,
      style: TextStyle(color: K.muted, fontSize: 12),
    ),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: InkChip(
                  AppScope.of(context).marathiMenus ? 'English' : 'मराठी',
                  key: const Key('language'),
                  onTap: () {
                    final app = AppScope.read(context);
                    app.setMarathiMenus(!app.marathiMenus);
                  },
                ),
              ),
              const Center(child: KaushalyaLogo(size: 110)),
              const SizedBox(height: 18),
              Text(
                K.name,
                textAlign: TextAlign.center,
                style: K.serifStyle(42),
              ),
              const SizedBox(height: 8),
              ..._pitch(context),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Google's four-colour G.
class _GooglePainter extends CustomPainter {
  const _GooglePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width * 0.21;
    final box = (Offset.zero & size).deflate(w / 2);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w;
    const deg = 3.14159265 / 180;
    for (final (from, sweep, color) in const [
      (-160.0, 118.0, 0xFFEA4335),
      (152.0, 49.0, 0xFFFBBC05),
      (48.0, 105.0, 0xFF34A853),
      (0.0, 49.0, 0xFF4285F4),
    ]) {
      canvas.drawArc(
        box,
        from * deg,
        sweep * deg,
        false,
        p..color = Color(color),
      );
    }
    canvas.drawRect(
      Rect.fromLTRB(
        size.width / 2,
        size.height / 2 - w / 2,
        size.width,
        size.height / 2 + w / 2,
      ),
      Paint()..color = const Color(0xFF4285F4),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
