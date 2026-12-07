import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';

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
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const SizedBox(height: 24),
                Text(
                  'ITI Trades',
                  style: t.textTheme.headlineLarge?.copyWith(
                    color: t.colorScheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Text('Teach and practise every ITI trade'),
                const SizedBox(height: 32),
                Text('I am a', style: t.textTheme.titleMedium),
                const SizedBox(height: 8),
                SegmentedButton<Role>(
                  segments: const [
                    ButtonSegment(
                      value: Role.instructor,
                      label: Text('Instructor'),
                      icon: Icon(Icons.school),
                    ),
                    ButtonSegment(
                      value: Role.trainee,
                      label: Text('Trainee'),
                      icon: Icon(Icons.person),
                    ),
                  ],
                  selected: {_role},
                  onSelectionChanged: (s) => setState(() => _role = s.first),
                ),
                const SizedBox(height: 20),
                TextField(
                  key: const Key('name'),
                  controller: _name,
                  decoration: const InputDecoration(
                    labelText: 'Your name',
                    border: OutlineInputBorder(),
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
                    border: OutlineInputBorder(),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(_error!, style: TextStyle(color: t.colorScheme.error)),
                ],
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _continue,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  child: const Text('Continue'),
                ),
                const SizedBox(height: 16),
                Text(
                  'Preview: no OTP is sent yet. Real login with OTP and '
                  'Google sign-in comes in a later step.',
                  style: t.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
