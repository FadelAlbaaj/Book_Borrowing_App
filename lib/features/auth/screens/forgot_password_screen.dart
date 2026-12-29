import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/theme/lumen_tokens.dart';
import '../providers/auth_provider.dart';
import '../services/auth_service.dart';

enum _Step { email, code, password }

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});
  static const route = '/forgot-password';

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  final _pass1Ctrl = TextEditingController();
  final _pass2Ctrl = TextEditingController();
  _Step _step = _Step.email;
  bool _loading = false;
  bool _hide = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _codeCtrl.dispose();
    _pass1Ctrl.dispose();
    _pass2Ctrl.dispose();
    super.dispose();
  }

  void _msg(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _run(Future<void> Function() action, VoidCallback onOk) async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await action();
      if (!mounted) return;
      onOk();
    } on AuthException catch (e) {
      if (mounted) _msg(e.message);
    } catch (_) {
      if (mounted) _msg('Something went wrong. Try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _submit() {
    final auth = ref.read(authServiceProvider);
    switch (_step) {
      case _Step.email:
        _run(() => auth.sendResetCode(_emailCtrl.text), () {
          _msg('We sent a code to your email.');
          setState(() => _step = _Step.code);
        });
      case _Step.code:
        _run(
          () => auth.verifyResetCode(_emailCtrl.text, _codeCtrl.text),
          () => setState(() => _step = _Step.password),
        );
      case _Step.password:
        _run(
          () => auth.resetPassword(
            email: _emailCtrl.text,
            code: _codeCtrl.text,
            password: _pass1Ctrl.text,
          ),
          () {
            _msg('Password updated. Please sign in.');
            Navigator.of(context).pop();
          },
        );
    }
  }

  Future<void> _resend() async {
    setState(() => _loading = true);
    try {
      await ref.read(authServiceProvider).sendResetCode(_emailCtrl.text);
      if (mounted) _msg('A new code was sent.');
    } on AuthException catch (e) {
      if (mounted) _msg(e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _back() {
    if (_step == _Step.email) {
      Navigator.of(context).pop();
    } else {
      setState(() => _step = _Step.values[_step.index - 1]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.lumen;
    final text = Theme.of(context).textTheme;
    final titles = {
      _Step.email: 'Forgot password',
      _Step.code: 'Enter the code',
      _Step.password: 'New password',
    };
    final subtitles = {
      _Step.email: 'Enter the email you registered with',
      _Step.code: 'Type the 6-digit code we emailed you',
      _Step.password: 'Choose a new password (min. 8 chars)',
    };

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: _loading ? null : _back,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  titles[_step]!,
                  textAlign: TextAlign.center,
                  style: text.headlineLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  subtitles[_step]!,
                  textAlign: TextAlign.center,
                  style: text.bodySmall?.copyWith(fontSize: 12.5),
                ),
                const SizedBox(height: 20),
                if (_step == _Step.email)
                  TextFormField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      hintText: 'Email',
                      prefixIcon: Icon(
                        Icons.email_rounded,
                        size: 20,
                        color: t.textMuted,
                      ),
                    ),
                    validator: (v) =>
                        RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                            .hasMatch((v ?? '').trim())
                        ? null
                        : 'Enter a valid email',
                  ),
                if (_step == _Step.code) ...[
                  TextFormField(
                    controller: _codeCtrl,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    decoration: InputDecoration(
                      hintText: '6-digit code',
                      counterText: '',
                      prefixIcon: Icon(
                        Icons.pin_rounded,
                        size: 20,
                        color: t.textMuted,
                      ),
                    ),
                    validator: (v) => (v ?? '').trim().length == 6
                        ? null
                        : 'Enter the 6 digits',
                  ),
                  TextButton(
                    onPressed: _loading ? null : _resend,
                    child: const Text('Resend code'),
                  ),
                ],
                if (_step == _Step.password) ...[
                  TextFormField(
                    controller: _pass1Ctrl,
                    obscureText: _hide,
                    decoration: InputDecoration(
                      hintText: 'New password',
                      prefixIcon: Icon(
                        Icons.lock_rounded,
                        size: 20,
                        color: t.textMuted,
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _hide
                              ? Icons.visibility_off_rounded
                              : Icons.visibility_rounded,
                          size: 20,
                          color: t.textMuted,
                        ),
                        onPressed: () => setState(() => _hide = !_hide),
                      ),
                    ),
                    validator: (v) => (v == null || v.length < 8)
                        ? 'Password must be at least 8 characters'
                        : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _pass2Ctrl,
                    obscureText: _hide,
                    decoration: InputDecoration(
                      hintText: 'Confirm password',
                      prefixIcon: Icon(
                        Icons.lock_outline_rounded,
                        size: 20,
                        color: t.textMuted,
                      ),
                    ),
                    validator: (v) =>
                        v != _pass1Ctrl.text ? 'Passwords do not match' : null,
                  ),
                ],
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: _loading ? null : _submit,
                  style: FilledButton.styleFrom(
                    disabledBackgroundColor: AppColors.primary,
                    disabledForegroundColor: AppColors.background,
                  ),
                  child: _loading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            color: AppColors.background,
                          ),
                        )
                      : Text(
                          _step == _Step.email
                              ? 'Send code'
                              : _step == _Step.code
                              ? 'Verify'
                              : 'Update password',
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
