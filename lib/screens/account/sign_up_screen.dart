import 'package:material_ui/material_ui.dart';

import '../../models/account.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../../widgets/layout.dart';

/// Reads "25/06/2006", "25-6-2006" or "25.06.2006". Null if not a real date.
DateTime? parseDob(String s) {
  final m = RegExp(r'^(\d{1,2})[/\-. ](\d{1,2})[/\-. ](\d{4})$')
      .firstMatch(s.trim());
  if (m == null) return null;
  final d = int.parse(m[1]!), mo = int.parse(m[2]!), y = int.parse(m[3]!);
  final date = DateTime(y, mo, d);
  if (date.day != d || date.month != mo || y < 1940) return null;
  return date;
}

String dobText(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

/// The one-time sign-up form, after the OTP check of a new number.
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key, required this.role, required this.phone});
  final Role role;
  final String phone;

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  late Role _role = widget.role;
  final _first = TextEditingController();
  final _middle = TextEditingController();
  final _last = TextEditingController();
  final _mr = TextEditingController();
  final _iti = TextEditingController();
  final _dob = TextEditingController();
  final _email = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_first, _middle, _last, _mr, _iti, _dob, _email]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: parseDob(_dob.text) ?? DateTime(now.year - 18),
      firstDate: DateTime(1940),
      lastDate: DateTime(now.year - 13, now.month, now.day),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );
    if (d != null) setState(() => _dob.text = dobText(d));
  }

  Future<void> _save() async {
    String cap(String s) => s
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .map((w) => w[0].toUpperCase() + w.substring(1))
        .join(' ');
    final dob = parseDob(_dob.text);
    final problem = checkSignUp(
      first: _first.text,
      last: _last.text,
      iti: _iti.text,
      dob: dob,
      phone: widget.phone,
      email: _email.text,
    );
    setState(() => _error = problem);
    if (problem != null) return;
    setState(() => _busy = true);
    final app = AppScope.of(context);
    final p = Profile(
      role: _role,
      first: cap(_first.text),
      middle: cap(_middle.text),
      last: cap(_last.text),
      nameMr: _mr.text.trim(),
      iti: _iti.text.trim(),
      dob: dob!,
      phone: widget.phone,
      email: _email.text.trim(),
    );
    Navigator.of(context).popUntil((r) => r.isFirst);
    await app.signUp(p);
  }

  Widget _field(
    String key,
    TextEditingController c,
    String label, {
    String? hint,
    TextInputType? type,
    Widget? suffix,
    bool words = true,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
      key: Key(key),
      controller: c,
      keyboardType: type,
      textCapitalization: words
          ? TextCapitalization.words
          : TextCapitalization.none,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        suffixIcon: suffix,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    Widget row(List<Widget> kids) => wide
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < kids.length; i++) ...[
                if (i > 0) const SizedBox(width: 12),
                Expanded(child: kids[i]),
              ],
            ],
          )
        : Column(children: kids);
    return Scaffold(
      backgroundColor: K.cream,
      appBar: AppBar(
        backgroundColor: K.cream,
        title: Text('Create your account', style: K.serifStyle(22)),
      ),
      body: SafeArea(
        child: MaxWidth(
          width: 760,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
            children: [
              Text(
                'Fill this once. Next time you log in with your mobile number '
                'and OTP only.',
                style: const TextStyle(color: K.muted),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  for (final r in Role.values) ...[
                    InkChip(
                      r == Role.instructor ? 'Instructor' : 'Trainee',
                      key: Key('signup_${r.name}'),
                      on: _role == r,
                      onTap: () => setState(() => _role = r),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              const Text('NAME (ENGLISH)', style: K.label),
              const SizedBox(height: 8),
              row([
                _field('first', _first, 'First name *'),
                _field('middle', _middle, 'Middle name'),
                _field('last', _last, 'Last name *'),
              ]),
              _field(
                'nameMr',
                _mr,
                'Full name in Marathi',
                hint: 'उदा. राहुल सुरेश मोरे',
                words: false,
              ),
              const SizedBox(height: 4),
              const Text('DETAILS', style: K.label),
              const SizedBox(height: 8),
              _field(
                'iti',
                _iti,
                'Name of your ITI *',
                hint: 'e.g. Govt. ITI Aundh, Pune',
              ),
              row([
                _field(
                  'dob',
                  _dob,
                  'Date of birth * (DD/MM/YYYY)',
                  type: TextInputType.datetime,
                  suffix: IconButton(
                    tooltip: 'Calendar',
                    icon: const Icon(Icons.calendar_month),
                    onPressed: _pickDob,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Mobile (verified)',
                      prefixIcon: Icon(Icons.verified, color: K.green),
                    ),
                    child: Text('+91 ${widget.phone}'),
                  ),
                ),
              ]),
              _field(
                'email',
                _email,
                'Gmail (optional)',
                type: TextInputType.emailAddress,
                words: false,
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    _error!,
                    style: const TextStyle(
                      color: Color(0xFFC62828),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              InkButton(
                key: const Key('createAccount'),
                label: 'Create account',
                color: K.green,
                onPressed: _busy ? null : _save,
              ),
              const SizedBox(height: 10),
              const Text(
                'Your trade is chosen on the next screen.',
                textAlign: TextAlign.center,
                style: TextStyle(color: K.muted, fontSize: 12.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
