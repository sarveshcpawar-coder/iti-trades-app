import 'package:material_ui/material_ui.dart';

import '../../models/account.dart';
import '../../state/accounts.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import 'sign_up_screen.dart';

/// Login: mobile number, then the OTP. A number that has no account yet goes
/// on to the sign-up form.
Future<void> showLogin(BuildContext context, Role role) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: K.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (_) => _LoginSheet(role: role, outer: context),
    );

class _LoginSheet extends StatefulWidget {
  const _LoginSheet({required this.role, required this.outer});
  final Role role;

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
    if (!widget.outer.mounted) return;
    final nav = Navigator.of(widget.outer);
    Navigator.of(context).pop();
    if (existing != null) {
      await app.signInWith(existing);
    } else {
      nav.push(
        MaterialPageRoute<void>(
          builder: (_) => SignUpScreen(role: widget.role, phone: phone),
        ),
      );
    }
  }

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
            sent ? 'Enter the OTP' : 'Log in or sign up',
            style: K.serifStyle(26),
          ),
          Text(
            sent
                ? 'We sent a 6-digit code by SMS to +91 $_sentTo'
                : 'Your mobile number is your login. We will send an OTP.',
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
          else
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
            key: Key(sent ? 'verifyOtp' : 'sendOtp'),
            label: sent ? 'Verify and continue' : 'Send OTP',
            onPressed: _busy ? null : (sent ? _verify : _send),
          ),
          if (sent)
            TextButton(
              key: const Key('changeNumber'),
              onPressed: () => setState(() {
                _sentTo = null;
                _otp.clear();
                _error = null;
              }),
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
