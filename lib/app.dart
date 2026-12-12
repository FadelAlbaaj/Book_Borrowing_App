import 'package:book_borrowing_app/core/theme/app_theme.dart';
import 'package:book_borrowing_app/core/theme/theme_mode_provider.dart';
import 'package:book_borrowing_app/main_shell_screen.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';



class BookBorrowingApp extends ConsumerWidget {
  const BookBorrowingApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentThemeMode = ref.watch(themeModeProvider);
    return MaterialApp(
      title: 'Lumen',

      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: currentThemeMode,

      debugShowCheckedModeBanner: false,


      initialRoute: '/home',
      routes: {
        '/login': (context) =>
            const Scaffold(body: Center(child: Text('Login'))),
        '/register': (context) =>
            const Scaffold(body: Center(child: Text('Register'))),
        '/home': (context) => const MainShellScreen(),
        //add more routes and replace with the actual screens
      },
    );
  }
}
