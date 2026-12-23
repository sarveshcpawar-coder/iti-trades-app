import 'package:material_ui/material_ui.dart';

import '../../models/account.dart';
import '../../services/identity.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../../widgets/layout.dart';

/// The details form: once after the first Google login, and again from
/// Profile when something needs correcting.
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key, required SignedIn this.who}) : edit = null;
  const SignUpScreen.edit({super.key, required Profile this.edit}) : who = null;

  final SignedIn? who;
  final Profile? edit;

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  late Role? _role = widget.edit?.role;
  late final List<String> _google = (widget.who?.name ?? '')
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .toList();
  late final _first = TextEditingController(
    text: widget.edit?.first ?? _google.firstOrNull ?? '',
  );
  late final _middle = TextEditingController(
    text:
        widget.edit?.middle ??
        (_google.length > 2
            ? _google.sublist(1, _google.length - 1).join(' ')
            : ''),
  );
  late final _last = TextEditingController(
    text: widget.edit?.last ?? (_google.length > 1 ? _google.last : ''),
  );
  late final _iti = TextEditingController(text: widget.edit?.iti);
  late final _phone = TextEditingController(text: widget.edit?.phone);
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_first, _middle, _last, _iti, _phone]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    String cap(String s) => s
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .map((w) => w[0].toUpperCase() + w.substring(1))
        .join(' ');
    final role = _role;
    final phone = cleanPhone(_phone.text);
    final problem = role == null
        ? 'Please choose Instructor or Trainee'
        : checkSignUp(
            first: _first.text,
            last: _last.text,
            iti: _iti.text,
            phone: phone,
          );
    setState(() => _error = problem);
    if (role == null || problem != null) return;
    setState(() => _busy = true);
    final app = AppScope.of(context);
    final nav = Navigator.of(context);
    final old = widget.edit;
    final p = Profile(
      uid: old?.uid ?? widget.who!.uid,
      role: role,
      first: cap(_first.text),
      middle: cap(_middle.text),
      last: cap(_last.text),
      nameMr: old?.nameMr ?? '',
      iti: _iti.text.trim(),
      phone: phone,
      email: old?.email ?? widget.who!.email,
      trades: old?.trades ?? const [],
      code: old?.code ?? '',
      teacher: old?.teacher ?? '',
    );
    if (old != null) {
      await app.editProfile(p);
      nav.pop();
      return;
    }
    try {
      await app.signUp(p);
      nav.popUntil((r) => r.isFirst);
    } catch (e) {
      debugPrint('Sign-up: $e');
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error =
            'Could not save your account. Please check the internet and '
            'try again.';
      });
    }
  }

  Widget _field(
    String key,
    TextEditingController c,
    String label, {
    String? hint,
    TextInputType? type,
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
      decoration: InputDecoration(labelText: label, hintText: hint),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final edit = widget.edit != null;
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
        title: Text(
          edit ? 'Edit my details' : 'Create your account',
          style: K.serifStyle(22),
        ),
      ),
      body: SafeArea(
        child: MaxWidth(
          width: 760,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
            children: [
              Text(
                'Google account: ${widget.edit?.email ?? widget.who!.email}',
                style: const TextStyle(color: K.muted),
              ),
              const SizedBox(height: 14),
              if (!edit) ...[
                const Text('I AM AN ITI *', style: K.label),
                const SizedBox(height: 8),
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
              ],
              const Text('NAME', style: K.label),
              const SizedBox(height: 8),
              row([
                _field('first', _first, 'First name *'),
                _field('middle', _middle, 'Middle name'),
                _field('last', _last, 'Last name *'),
              ]),
              const SizedBox(height: 4),
              const Text('DETAILS', style: K.label),
              const SizedBox(height: 8),
              _field(
                'iti',
                _iti,
                'Name of your ITI *',
                hint: 'e.g. Govt. ITI Aundh, Pune',
              ),
              _field(
                'phone',
                _phone,
                'Mobile number *',
                hint: '10 digits',
                type: TextInputType.phone,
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
                label: edit
                    ? 'Save'
                    : _busy
                    ? 'Please wait…'
                    : 'Create account',
                color: K.green,
                onPressed: _busy ? null : _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
