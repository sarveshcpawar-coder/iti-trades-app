import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../theme.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  Role _role = Role.instructor;
  String? _error;

  Future<void> _continue() async {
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
    await AppScope.of(context).signIn(name, phone, _role);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      backgroundColor: Brand.page,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Navy hero with logo and name
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Brand.navySoft, Brand.navyDeep],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 56),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const BrandLogo(size: 64),
                      const SizedBox(height: 18),
                      const Text(
                        Brand.name,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          height: 1.05,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        Brand.tagline,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        Brand.taglineEn,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.75),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _HeroBadge(Icons.verified, 'DGT / NSQF syllabus'),
                          _HeroBadge(Icons.translate, 'मराठी + English'),
                          _HeroBadge(Icons.lock, 'Google Play payments'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Sign-in card overlapping the hero
            Transform.translate(
              offset: const Offset(0, -32),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Brand.navy.withValues(alpha: 0.12),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'I am a',
                            style: t.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: _RoleTile(
                                  icon: Icons.co_present,
                                  title: 'Instructor',
                                  sub: 'शिल्प निदेशक',
                                  selected: _role == Role.instructor,
                                  onTap: () =>
                                      setState(() => _role = Role.instructor),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _RoleTile(
                                  icon: Icons.engineering,
                                  title: 'Trainee',
                                  sub: 'प्रशिक्षणार्थी',
                                  selected: _role == Role.trainee,
                                  onTap: () =>
                                      setState(() => _role = Role.trainee),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          TextField(
                            key: const Key('name'),
                            controller: _name,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                              labelText: 'Your name',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            key: const Key('phone'),
                            controller: _phone,
                            keyboardType: TextInputType.phone,
                            decoration: const InputDecoration(
                              labelText: 'Mobile number',
                              prefixText: '+91 ',
                              prefixIcon: Icon(Icons.phone_android),
                            ),
                          ),
                          if (_error != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              _error!,
                              style: TextStyle(color: t.colorScheme.error),
                            ),
                          ],
                          const SizedBox(height: 18),
                          FilledButton(
                            onPressed: _continue,
                            child: const Text('Continue'),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Test version: no OTP is sent yet.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Brand.muted, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroBadge extends StatelessWidget {
  const _HeroBadge(this.icon, this.text);
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(99),
      border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Brand.saffron),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

class _RoleTile extends StatelessWidget {
  const _RoleTile({
    required this.icon,
    required this.title,
    required this.sub,
    required this.selected,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String sub;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? Brand.saffronSoft : const Color(0xFFF7F9FC),
    borderRadius: BorderRadius.circular(14),
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? Brand.saffron : Brand.line,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, size: 30, color: selected ? Brand.saffron : Brand.muted),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: selected ? Brand.navy : Brand.ink,
              ),
            ),
            Text(
              sub,
              style: const TextStyle(fontSize: 12.5, color: Brand.muted),
            ),
          ],
        ),
      ),
    ),
  );
}
