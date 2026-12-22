import 'phone_check.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/theme/lumen_tokens.dart';

/// The login form (title, phone, password, button, link to register).
/// Lives under the gradient header of AuthScreen and fades in while the
/// header shrinks ([reveal] is the 0 -> 1 animation of that morph).
class LoginForm extends StatefulWidget {
  const LoginForm({
    super.key,
    required this.reveal,
    required this.onCreateAccount,
    required this.onSignedIn,
  });

  final Animation<double> reveal;
  final VoidCallback onCreateAccount;
  final VoidCallback onSignedIn;

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _phoneCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _hidePass = true;
  bool _loading = false;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  String _digits(String s) => s.replaceAll(RegExp(r'\D'), '');

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    // TODO(Dev1): replace with AuthService.login(phone, password) through the
    // auth provider, save the token, and show the server error if it fails.
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;

    setState(() => _loading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Welcome back to Lumen!')),
    );
    widget.onSignedIn();
  }

  /// Fade + slide-up, staggered by [index], driven by the header morph.
  Widget _reveal(int index, Widget child) {
    final start = 0.35 + 0.06 * index;
    final end = (start + 0.4).clamp(0.0, 1.0);
    final anim = widget.reveal.drive(
      CurveTween(curve: Interval(start, end, curve: Curves.easeOutCubic)),
    );
    return FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: anim.drive(
          Tween(begin: const Offset(0, 0.12), end: Offset.zero),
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
              'Welcome Back',
              textAlign: TextAlign.center,
              style: text.headlineLarge,
            ),
          ),
          const SizedBox(height: 4),
          _reveal(
            1,
            Text(
              'Sign in with your mobile phone number',
              textAlign: TextAlign.center,
              style: text.bodySmall?.copyWith(fontSize: 12.5),
            ),
          ),
          const SizedBox(height: 16),
          _reveal(
            2,
            TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9+\s]')),
              ],
              decoration: InputDecoration(
                hintText: 'Mobile Phone (+963 9XX...)',
                prefixIcon: Icon(Icons.phone_rounded,
                    size: 20, color: t.textMuted),
                suffixIcon: PhoneCheck(controller: _phoneCtrl),
              ),
              validator: (v) => _digits(v ?? '').length < 9
                  ? 'Enter a valid mobile number (9+ digits)'
                  : null,
            ),
          ),
          const SizedBox(height: 10),
          _reveal(
            3,
            TextFormField(
              controller: _passCtrl,
              obscureText: _hidePass,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                hintText: 'Password',
                prefixIcon:
                    Icon(Icons.lock_rounded, size: 20, color: t.textMuted),
                suffixIcon: IconButton(
                  icon: Icon(
                    _hidePass
                        ? Icons.visibility_off_rounded
                        : Icons.visibility_rounded,
                    size: 20,
                    color: t.textMuted,
                  ),
                  onPressed: () => setState(() => _hidePass = !_hidePass),
                ),
              ),
              validator: (v) =>
                  (v == null || v.isEmpty) ? 'Enter your password' : null,
            ),
          ),
          const SizedBox(height: 18),
          _reveal(
            4,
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
                    : const Text('Sign In'),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _reveal(
            5,
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  "Don't have an account?",
                  style: text.bodySmall?.copyWith(fontSize: 12.5),
                ),
                TextButton(
                  onPressed: _loading ? null : widget.onCreateAccount,
                  child: const Text(
                    'Create Account',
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

// /// Small green check that pops in once the phone number has 9+ digits.
// class _PhoneCheck extends StatelessWidget {
//   const _PhoneCheck({required this.controller});

//   final TextEditingController controller;

//   @override
//   Widget build(BuildContext context) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;
//     final bg = isDark ? const Color(0x2E7DBD93) : AppColors.successBackgroundLight;
//     final fg = isDark ? AppColors.successDark : AppColors.successLight;

//     return ValueListenableBuilder<TextEditingValue>(
//       valueListenable: controller,
//       builder: (_, value, _) {
//         final valid = value.text.replaceAll(RegExp(r'\D'), '').length >= 9;
//         return Padding(
//           padding: const EdgeInsetsDirectional.only(end: 12),
//           child: Center(
//             widthFactor: 1,
//             child: AnimatedScale(
//               scale: valid ? 1 : 0.7,
//               duration: const Duration(milliseconds: 200),
//               child: AnimatedOpacity(
//                 opacity: valid ? 1 : 0,
//                 duration: const Duration(milliseconds: 200),
//                 child: Container(
//                   width: 22,
//                   height: 22,
//                   decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
//                   child: Icon(Icons.check_rounded, size: 14, color: fg),
//                 ),
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
// }