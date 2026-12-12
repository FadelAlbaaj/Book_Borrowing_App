//theme + language +...
import 'package:book_borrowing_app/features/favorites/screens/favorites_screen.dart';
import 'package:book_borrowing_app/features/orders/screens/orders_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart'; //language later
import 'package:flutter_riverpod/flutter_riverpod.dart'; //provider
import 'package:shared_preferences/shared_preferences.dart';
import 'package:book_borrowing_app/features/bag/screens/borrow_bag_screen.dart';
import 'core/theme/app_theme.dart';

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    _loadTheme();
    return ThemeMode.light;
  }

  static const String _key = "theme_mode";

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool(_key) ?? false;
    state = isDark ? ThemeMode.dark : ThemeMode.light;
  }

  Future<void> toggleTheme(bool isDark) async {
    state = isDark ? ThemeMode.dark : ThemeMode.light;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, isDark);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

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

      //here we should add the routed
      //(Navigator.pushNamed(context,'/register) or
      // Navigator.pushReplacementNamed(context,'/home'))
      initialRoute: '/order',
      routes: {
        //test
        '/splash': (context) => Consumer(
          builder: (BuildContext context, WidgetRef ref, Widget? child) {
            final mode = ref.watch(themeModeProvider);
            final isDark = mode == ThemeMode.dark;
            return Scaffold(
              appBar: AppBar(
                title: const Text('Lumen'),
                actions: [
                  IconButton(
                    onPressed: () {
                      ref.read(themeModeProvider.notifier).toggleTheme(!isDark);
                    },
                    icon: Icon(!isDark ? Icons.light_mode : Icons.dark_mode),
                  ),
                ],
              ),
              body: Center(child: Text('Splash')),
            );
          },
        ),
        '/login': (context) =>
            const Scaffold(body: Center(child: Text('Login'))),
        '/register': (context) =>
            const Scaffold(body: Center(child: Text('Register'))),
        '/home': (context) => const Scaffold(body: Center(child: Text('home'))),
        //add more routes and replace with the actual screens
        '/favorites': (context) => const FavoritesScreen(),
        /*-------------------------------------------------*/
        '/bag': (context) => const BorrowBagScreen(),
        /*-------------------------------------------------*/
        '/order': (context) => const OrdersScreen(),
        
      },
    );
  }
}
