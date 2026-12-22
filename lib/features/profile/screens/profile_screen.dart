import 'package:book_borrowing_app/core/constants/app_colors.dart';
import 'package:book_borrowing_app/core/theme/lumen_tokens.dart';
import 'package:book_borrowing_app/core/theme/theme_mode_provider.dart';
import 'package:book_borrowing_app/features/auth/providers/auth_provider.dart';
import 'package:book_borrowing_app/features/auth/screens/auth_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You will need to sign in again.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    await ref.read(authProvider.notifier).logout();
    if (!context.mounted) return;
    Navigator.of(context)
        .pushNamedAndRemoveUntil(AuthScreen.loginRoute, (_) => false);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.lumen;
    final text = Theme.of(context).textTheme;
    final user = ref.watch(authProvider).user;
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;
    final name = (user?.name.isNotEmpty ?? false) ? user!.name : 'Reader';
    final initial = name.characters.first.toUpperCase();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          // Bottom padding keeps the last item above the floating dock.
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 130),
          children: [
            Center(
              child: CircleAvatar(
                radius: 42,
                backgroundColor: AppColors.primary,
                child: Text(
                  initial,
                  style: text.headlineMedium?.copyWith(
                    color: AppColors.background,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(name, textAlign: TextAlign.center, style: text.titleLarge),
            const SizedBox(height: 4),
            Text(
              user?.phone ?? '',
              textAlign: TextAlign.center,
              style: text.bodySmall?.copyWith(fontSize: 13),
            ),
            const SizedBox(height: 28),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    secondary: Icon(
                      Icons.dark_mode_rounded,
                      color: t.textMuted,
                    ),
                    title: const Text('Dark mode'),
                    value: isDark,
                    onChanged: (v) =>
                        ref.read(themeModeProvider.notifier).toggleTheme(v),
                  ),
                  Divider(height: 1, color: t.border),
                  ListTile(
                    leading: Icon(Icons.language_rounded, color: t.textMuted),
                    title: const Text('Language'),
                    subtitle: const Text('English'),
                    // TODO(Day 3): switch Arabic / English here.
                    onTap: () {},
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () => _confirmLogout(context, ref),
              icon: Icon(Icons.logout_rounded, color: t.danger),
              label: Text('Log out', style: TextStyle(color: t.danger)),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                shape: const StadiumBorder(),
                side: BorderSide(color: t.danger),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
