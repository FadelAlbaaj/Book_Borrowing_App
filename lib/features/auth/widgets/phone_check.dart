// lib/features/auth/widgets/phone_check.dart
import 'package:material_ui/material_ui.dart';
import '../../../core/constants/app_colors.dart';

class PhoneCheck extends StatelessWidget {
  const PhoneCheck({super.key, required this.controller});
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg =
        isDark ? const Color(0x2E7DBD93) : AppColors.successBackgroundLight;
    final fg = isDark ? AppColors.successDark : AppColors.successLight;

    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (_, value, _) {
        final valid = value.text.replaceAll(RegExp(r'\D'), '').length >= 9;
        return Padding(
          padding: const EdgeInsetsDirectional.only(end: 12),
          child: Center(
            widthFactor: 1,
            child: AnimatedScale(
              scale: valid ? 1 : 0.7,
              duration: const Duration(milliseconds: 200),
              child: AnimatedOpacity(
                opacity: valid ? 1 : 0,
                duration: const Duration(milliseconds: 200),
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                  child: Icon(Icons.check_rounded, size: 14, color: fg),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}