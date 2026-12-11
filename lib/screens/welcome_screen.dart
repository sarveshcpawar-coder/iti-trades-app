import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/layout.dart';

/// First screen: what the app is, who it is for, and sign-in.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  Role _role = Role.instructor;

  List<Widget> _pitch(BuildContext context) => [
    Text.rich(
      TextSpan(
        children: [
          const TextSpan(text: 'Learn the trade.\n'),
          TextSpan(
            text: 'Teach it ',
            style: K.serifStyle(34, color: K.saffron),
          ),
          const TextSpan(text: 'better.'),
        ],
      ),
      style: K.serifStyle(34),
    ),
    const SizedBox(height: 6),
    Text(K.tagMr, style: K.mrStyle(16, color: K.green)),
    const SizedBox(height: 18),
    Row(
      children: [
        Expanded(
          child: _RoleCard(
            key: const Key('role_instructor'),
            title: "I'm an Instructor",
            sub: 'Plans, papers, lab',
            selected: _role == Role.instructor,
            onTap: () => setState(() => _role = Role.instructor),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _RoleCard(
            key: const Key('role_trainee'),
            title: "I'm a Trainee",
            sub: 'Mock tests, practice',
            selected: _role == Role.trainee,
            onTap: () => setState(() => _role = Role.trainee),
          ),
        ),
      ],
    ),
    const SizedBox(height: 16),
    InkButton(
      key: const Key('continue'),
      label: 'Continue',
      color: K.ink,
      icon: Icons.arrow_forward,
      onPressed: () => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: K.cream,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        constraints: const BoxConstraints(maxWidth: 560),
        builder: (_) => _SignInSheet(role: _role),
      ),
    ),
    const SizedBox(height: 16),
    const Text(
      K.notGovt,
      textAlign: TextAlign.center,
      style: TextStyle(color: K.muted, fontSize: 12),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final logo = Row(
      children: [
        const KaushalyaLogo(size: 40),
        const SizedBox(width: 10),
        Text(K.name, style: K.serifStyle(24)),
      ],
    );
    if (isWide(context)) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 560),
                          child: const _HeroBoard(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                    Expanded(
                      flex: 4,
                      child: ListView(
                        shrinkWrap: true,
                        children: [
                          logo,
                          const SizedBox(height: 28),
                          ..._pitch(context),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
          children: [
            logo,
            const SizedBox(height: 16),
            const _HeroBoard(),
            const SizedBox(height: 20),
            ..._pitch(context),
          ],
        ),
      ),
    );
  }
}

/// The green board with four tilted trade tiles.
class _HeroBoard extends StatelessWidget {
  const _HeroBoard();

  @override
  Widget build(BuildContext context) {
    Widget tile(String art, String cap, Color bg, double angle) =>
        Transform.rotate(
          angle: angle,
          child: InkBox(
            color: bg,
            radius: 18,
            shadow: 3,
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Art(art, height: 92),
                Text(
                  cap,
                  style: const TextStyle(
                    fontFamily: K.hand,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        );
    return AspectRatio(
      aspectRatio: 1.05,
      child: Container(
        decoration: BoxDecoration(
          color: K.green,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: K.ink, width: 2),
        ),
        child: Stack(
          children: [
            const Positioned.fill(child: _Grid()),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(
                          child: tile(
                            'vice',
                            'Fitter',
                            const Color(0xFFFFF3C4),
                            -0.08,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: tile(
                            'elec',
                            'Electrician',
                            const Color(0xFFE3F4FF),
                            0.07,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(
                          child: tile(
                            'pipe',
                            'Plumber',
                            const Color(0xFFE2F7EE),
                            0.05,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: tile(
                            'weld',
                            'Welder',
                            const Color(0xFFFFE6F0),
                            -0.07,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Align(
              alignment: Alignment(0, 0.02),
              child: Sticker(
                '+ all ITI trades',
                color: K.sun,
                textColor: K.ink,
                angle: -0.06,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Faint blueprint grid on green.
class _Grid extends StatelessWidget {
  const _Grid();

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(26),
    child: CustomPaint(painter: _GridPainter()),
  );
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = K.green2.withValues(alpha: 0.6)
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 22) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    }
    for (double y = 0; y < size.height; y += 22) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    super.key,
    required this.title,
    required this.sub,
    required this.selected,
    required this.onTap,
  });
  final String title;
  final String sub;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkBox(
    color: selected ? K.sun : K.paper,
    radius: 18,
    shadow: selected ? 4 : 2,
    onTap: onTap,
    padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
            ),
            if (selected) const Icon(Icons.check_circle, size: 18),
          ],
        ),
        Text(sub, style: const TextStyle(fontSize: 12.5, color: K.ink)),
      ],
    ),
  );
}

/// Name and mobile number. A real OTP and Google sign-in come with the
/// server step.
class _SignInSheet extends StatefulWidget {
  const _SignInSheet({required this.role});
  final Role role;

  @override
  State<_SignInSheet> createState() => _SignInSheetState();
}

class _SignInSheetState extends State<_SignInSheet> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  String? _error;

  Future<void> _go() async {
    final name = _name.text.trim();
    final phone = _phone.text.replaceAll(RegExp(r'\D'), '');
    if (name.isEmpty) {
      setState(() => _error = 'Please enter your name');
      return;
    }
    if (phone.length != 10) {
      setState(() => _error = 'Please enter a 10-digit mobile number');
      return;
    }
    final app = AppScope.of(context);
    Navigator.of(context).pop();
    await app.signIn(name, phone, widget.role);
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      20,
      22,
      20,
      20 + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.role == Role.instructor
              ? 'Hello, instructor'
              : 'Hello, trainee',
          style: K.serifStyle(26),
        ),
        const Text('Tell us who you are', style: TextStyle(color: K.muted)),
        const SizedBox(height: 16),
        TextField(
          key: const Key('name'),
          controller: _name,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            hintText: 'Your name',
            prefixIcon: Icon(Icons.person_outline),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('phone'),
          controller: _phone,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            hintText: 'Mobile number',
            prefixText: '+91 ',
            prefixIcon: Icon(Icons.phone_android),
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(
            _error!,
            style: const TextStyle(
              color: Color(0xFFC62828),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        const SizedBox(height: 16),
        InkButton(key: const Key('signIn'), label: 'Start', onPressed: _go),
        const SizedBox(height: 10),
        const Text(
          'Test version: no OTP is sent yet. Google sign-in comes '
          'before launch.',
          textAlign: TextAlign.center,
          style: TextStyle(color: K.muted, fontSize: 12.5),
        ),
      ],
    ),
  );
}
