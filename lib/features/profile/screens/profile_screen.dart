import 'package:book_borrowing_app/core/constants/app_colors.dart';
import 'package:book_borrowing_app/core/theme/lumen_tokens.dart';
import 'package:book_borrowing_app/core/theme/theme_mode_provider.dart';
import 'package:book_borrowing_app/features/auth/providers/auth_provider.dart';
import 'package:book_borrowing_app/features/auth/screens/auth_screen.dart';
import 'package:book_borrowing_app/features/profile/providers/balance_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final user = ref.watch(authProvider).user;
    final balanceAsync = ref.watch(userBalanceProvider);
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;
    final name = (user?.name.isNotEmpty ?? false) ? user!.name : 'Reader';
    final initial = name.characters.first.toUpperCase();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(userBalanceProvider.future),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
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
              const SizedBox(height: 24),

              // Account Balance Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 16,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: cs.primary.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.account_balance_wallet_rounded,
                          color: cs.primary,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Account Balance',
                              style: text.bodySmall?.copyWith(
                                color: t.textMuted,
                              ),
                            ),
                            const SizedBox(height: 2),
                            balanceAsync.when(
                              data: (balance) => Text(
                                '\$${balance.toStringAsFixed(2)}',
                                style: text.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: cs.primary,
                                ),
                              ),
                              loading: () => Text(
                                'Loading...',
                                style: text.titleMedium?.copyWith(
                                  color: t.textMuted,
                                ),
                              ),
                              error: (_, _) => Text(
                                'Tap refresh to retry',
                                style: text.bodyMedium?.copyWith(
                                  color: t.danger,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Refresh balance',
                        onPressed: balanceAsync.isLoading
                            ? null
                            : () => ref.invalidate(userBalanceProvider),
                        icon: Icon(Icons.refresh_rounded, color: t.textMuted),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),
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
                      leading: Icon(
                        Icons.bar_chart_rounded,
                        color: t.textMuted,
                      ),
                      title: const Text('Reports'),
                      subtitle: const Text('Coming soon'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        // TODO: Navigate to ReportsScreen (GET /reports/users)
                      },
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
      ),
    );
  }
}
