import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/theme/lumen_tokens.dart';
import '../providers/auth_provider.dart';
import '../services/auth_service.dart';
import 'phone_check.dart';

class RegisterForm extends ConsumerStatefulWidget {
  final Animation<double> reveal;
  final VoidCallback onBackToLogin;
  final VoidCallback onRegistered;

  const RegisterForm({
    super.key,
    required this.reveal,
    required this.onBackToLogin,
    required this.onRegistered,
  });

  @override
  ConsumerState<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends ConsumerState<RegisterForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _pass1Ctrl = TextEditingController();
  final _pass2Ctrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  bool _hidePass1 = true;
  bool _hidePass2 = true;
  bool _loading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _pass1Ctrl.dispose();
    _pass2Ctrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  String _digits(String s) => s.replaceAll(RegExp(r'\D'), '');

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      await ref
          .read(authProvider.notifier)
          .register(
            name: _nameCtrl.text.trim(),
            phone: _phoneCtrl.text.replaceAll(RegExp(r'\s'), ''),
            email: _emailCtrl.text.trim(),
            password: _pass1Ctrl.text,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Account created! Welcome to Lumen.')),
      );
      widget.onRegistered();
    } on AuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Something went wrong. Try again.')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _reveal(int index, Widget child) {
    final start = 0.05 * index;
    final end = (start + 0.45).clamp(0.0, 1.0);
    final anim = widget.reveal.drive(
      CurveTween(curve: Interval(start, end, curve: Curves.easeOutCubic)),
    );
    return FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: anim.drive(
          Tween(begin: const Offset(0, 0.10), end: Offset.zero),
        ),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.lumen;
    final text = Theme.of(context).textTheme;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _reveal(
            0,
            Text(
              'Create Account',
              textAlign: TextAlign.center,
              style: text.headlineLarge,
            ),
          ),
          const SizedBox(height: 4),
          _reveal(
            1,
            Text(
              'Register via your mobile phone number',
              textAlign: TextAlign.center,
              style: text.bodySmall?.copyWith(fontSize: 12.5),
            ),
          ),
          const SizedBox(height: 14),
          _reveal(
            2,
            TextFormField(
              controller: _nameCtrl,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                hintText: 'First and last name',
                prefixIcon: Icon(
                  Icons.person_rounded,
                  size: 20,
                  color: t.textMuted,
                ),
              ),
              validator: (v) {
                final parts = (v ?? '').trim().split(RegExp(r'\s+'));
                if (parts.length < 2 || parts.first.isEmpty) {
                  return 'Enter your first and last name';
                }
                if (parts.first.length > 15 ||
                    parts.sublist(1).join(' ').length > 15) {
                  return 'Each name must be 15 characters or fewer';
                }
                return null;
              },
            ),
          ),
          const SizedBox(height: 10),
          _reveal(
            3,
            TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9+\s]')),
              ],
              decoration: InputDecoration(
                hintText: 'Mobile Phone (09XXXXXXXX)',
                prefixIcon: Icon(
                  Icons.phone_rounded,
                  size: 20,
                  color: t.textMuted,
                ),
                suffixIcon: PhoneCheck(controller: _phoneCtrl),
              ),
              validator: (v) => _digits(v ?? '').length < 9
                  ? 'Enter a valid mobile number (9+ digits)'
                  : null,
            ),
          ),
          const SizedBox(height: 10),
          _reveal(
            4,
            TextFormField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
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
          ),
          const SizedBox(height: 10),
          _reveal(
            5,
            TextFormField(
              controller: _pass1Ctrl,
              obscureText: _hidePass1,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                hintText: 'Password (min. 8 chars)',
                prefixIcon: Icon(
                  Icons.lock_rounded,
                  size: 20,
                  color: t.textMuted,
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    _hidePass1
                        ? Icons.visibility_off_rounded
                        : Icons.visibility_rounded,
                    size: 20,
                    color: t.textMuted,
                  ),
                  onPressed: () => setState(() => _hidePass1 = !_hidePass1),
                ),
              ),
              validator: (v) => (v == null || v.length < 8)
                  ? 'Password must be at least 8 characters'
                  : null,
            ),
          ),
          const SizedBox(height: 10),
          _reveal(
            6,
            TextFormField(
              controller: _pass2Ctrl,
              obscureText: _hidePass2,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                hintText: 'Confirm Password',
                prefixIcon: Icon(
                  Icons.lock_outline_rounded,
                  size: 20,
                  color: t.textMuted,
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    _hidePass2
                        ? Icons.visibility_off_rounded
                        : Icons.visibility_rounded,
                    size: 20,
                    color: t.textMuted,
                  ),
                  onPressed: () => setState(() => _hidePass2 = !_hidePass2),
                ),
              ),
              validator: (v) =>
                  (v != _pass1Ctrl.text) ? 'Passwords do not match' : null,
            ),
          ),
          const SizedBox(height: 18),
          _reveal(
            7,
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.28),
                    blurRadius: 22,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: FilledButton(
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
                    : const Text('Create Account'),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _reveal(
            8,
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Already have an account?',
                  style: text.bodySmall?.copyWith(fontSize: 12.5),
                ),
                TextButton(
                  onPressed: _loading ? null : widget.onBackToLogin,
                  child: const Text(
                    'Sign In',
                    style: TextStyle(fontSize: 12.5),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
