import 'package:material_ui/material_ui.dart';

import '../../models/account.dart';
import '../../state/accounts.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import 'sign_up_screen.dart';

/// Mobile number, then the OTP. With [create], a new number goes on to the
/// sign-up form; at login it is told that it has no account yet. A number
/// that already has an account is logged in either way.
Future<void> showLogin(BuildContext context, {bool create = false}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: K.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (_) => _LoginSheet(create: create, outer: context),
    );

class _LoginSheet extends StatefulWidget {
  const _LoginSheet({required this.create, required this.outer});
  final bool create;

  /// The welcome screen's context, to open sign-up after the sheet closes.
  final BuildContext outer;

  @override
  State<_LoginSheet> createState() => _LoginSheetState();
}

class _LoginSheetState extends State<_LoginSheet> {
  final _phone = TextEditingController();
  final _otp = TextEditingController();
  String? _sentTo;
  String? _error;
  bool _busy = false;

  /// Logged in with a correct OTP, but this number has not signed up.
  bool _noAccount = false;

  @override
  void dispose() {
    _phone.dispose();
    _otp.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final phone = cleanPhone(_phone.text);
    if (!isMobile(phone)) {
      setState(() => _error = 'Please enter a 10-digit mobile number');
      return;
    }
    setState(() => _busy = true);
    await AppScope.of(context).accounts.sendOtp(phone);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _sentTo = phone;
      _error = null;
    });
  }

  Future<void> _verify() async {
    final app = AppScope.of(context);
    final phone = _sentTo!;
    setState(() => _busy = true);
    final ok = await app.accounts.verifyOtp(phone, _otp.text);
    if (!mounted) return;
    if (!ok) {
      setState(() {
        _busy = false;
        _error = 'That OTP is not right. Please check the SMS.';
      });
      return;
    }
    final existing = await app.accounts.find(phone);
    if (!mounted) return;
    if (existing != null) {
      Navigator.of(context).pop();
      await app.signInWith(existing);
    } else if (widget.create) {
      _openSignUp();
    } else {
      setState(() {
        _busy = false;
        _error = null;
        _noAccount = true;
      });
    }
  }

  void _openSignUp() {
    if (!widget.outer.mounted) return;
    final nav = Navigator.of(widget.outer);
    Navigator.of(context).pop();
    nav.push(
      MaterialPageRoute<void>(builder: (_) => SignUpScreen(phone: _sentTo!)),
    );
  }

  void _changeNumber() => setState(() {
    _sentTo = null;
    _otp.clear();
    _error = null;
    _noAccount = false;
  });

  @override
  Widget build(BuildContext context) {
    final sent = _sentTo != null;
    return Padding(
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
            _noAccount
                ? 'No account yet'
                : sent
                ? 'Enter the OTP'
                : widget.create
                ? 'Create account'
                : 'Login',
            style: K.serifStyle(26),
          ),
          Text(
            _noAccount
                ? '+91 $_sentTo has not signed up. Create an account with '
                      'this number, or go back and use another one.'
                : sent
                ? 'We sent a 6-digit code by SMS to +91 $_sentTo'
                : 'Enter your mobile number. We will send an OTP.',
            style: const TextStyle(color: K.muted),
          ),
          const SizedBox(height: 16),
          if (!sent)
            TextField(
              key: const Key('phone'),
              controller: _phone,
              autofocus: true,
              keyboardType: TextInputType.phone,
              maxLength: 16,
              decoration: const InputDecoration(
                counterText: '',
                hintText: 'Mobile number',
                prefixText: '+91 ',
                prefixIcon: Icon(Icons.phone_android),
              ),
              onSubmitted: (_) => _send(),
            )
          else if (!_noAccount)
            TextField(
              key: const Key('otp'),
              controller: _otp,
              autofocus: true,
              keyboardType: TextInputType.number,
              maxLength: 6,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 26,
                letterSpacing: 14,
                fontWeight: FontWeight.w800,
              ),
              decoration: const InputDecoration(
                counterText: '',
                hintText: '••••••',
              ),
              onSubmitted: (_) => _verify(),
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
          InkButton(
            key: Key(
              _noAccount
                  ? 'signUpNow'
                  : sent
                  ? 'verifyOtp'
                  : 'sendOtp',
            ),
            label: _noAccount
                ? 'Create account'
                : sent
                ? (widget.create ? 'Verify and continue' : 'Login')
                : 'Send OTP',
            onPressed: _busy
                ? null
                : _noAccount
                ? _openSignUp
                : sent
                ? _verify
                : _send,
          ),
          if (sent)
            TextButton(
              key: const Key('changeNumber'),
              onPressed: _changeNumber,
              child: const Text('Change number'),
            ),
          if (AppScope.of(context).accounts is PreviewAccounts) ...[
            const SizedBox(height: 6),
            const Text(
              'Test version: no SMS is sent yet. Use OTP '
              '${PreviewAccounts.testOtp}.',
              textAlign: TextAlign.center,
              style: TextStyle(color: K.muted, fontSize: 12.5),
            ),
          ],
        ],
      ),
    );
  }
}
