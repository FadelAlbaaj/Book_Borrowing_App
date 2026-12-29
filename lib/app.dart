import 'package:book_borrowing_app/core/theme/app_theme.dart';
import 'package:book_borrowing_app/core/theme/theme_mode_provider.dart';
//import 'package:book_borrowing_app/core/navigation/navigation_provider.dart';
import 'package:book_borrowing_app/core/navigation/navigator_key.dart';
import 'package:book_borrowing_app/features/auth/screens/auth_screen.dart';
import 'package:book_borrowing_app/main_shell_screen.dart';
import 'package:book_borrowing_app/features/auth/screens/forgot_password_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BookBorrowingApp extends ConsumerWidget {
  const BookBorrowingApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentThemeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'Lumen',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: currentThemeMode,
      debugShowCheckedModeBanner: false,

      home: const AuthScreen(),
      routes: {
        AuthScreen.loginRoute: (context) =>
            const AuthScreen(startAtLogin: true),
        ForgotPasswordScreen.route: (context) => const ForgotPasswordScreen(),
        AuthScreen.registerRoute: (context) =>
            const AuthScreen(startAtRegister: true),
        AuthScreen.homeRoute: (context) => const MainShellScreen(),
      },
    );
  }
}
