import 'package:book_borrowing_app/core/navigation/navigation_provider.dart';
import 'package:book_borrowing_app/core/widgets/lumen_floating_dock.dart';
import 'package:book_borrowing_app/core/widgets/lumen_widgets.dart';
import 'package:book_borrowing_app/features/bag/providers/borrow_bag_provider.dart';
import 'package:book_borrowing_app/features/bag/screens/borrow_bag_screen.dart';
import 'package:book_borrowing_app/features/books/screens/home_screen.dart';
import 'package:book_borrowing_app/features/favorites/screens/favorites_screen.dart';
import 'package:book_borrowing_app/features/orders/screens/orders_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MainShellScreen extends ConsumerWidget {
  const MainShellScreen({super.key});

  static const _tabs = <Widget>[
    BorrowBagScreen(),
    OrdersScreen(),
    HomeScreen(),
    FavoritesScreen(),
    _PlaceholderTab(
      message: 'Profile, theme, and reading reports are on the way.',
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(bottomNavIndexProvider);
    final bagCount = ref.watch(borrowBagCountProvider);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      extendBody: true,
      body: IndexedStack(index: currentIndex, children: _tabs),
      bottomNavigationBar: LumenFloatingDock(
        currentIndex: currentIndex,
        borrowBagCount: bagCount,
        onTabSelected: (index) =>
            ref.read(bottomNavIndexProvider.notifier).setIndex(index),
      ),
    );
  }
}

class _PlaceholderTab extends StatelessWidget {
  final String message;

  const _PlaceholderTab({required this.message});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(bottom: false, child: LumenStatusView(message: message)),
    );
  }
}
