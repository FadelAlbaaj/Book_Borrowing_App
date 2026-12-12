import 'package:book_borrowing_app/core/navigation/navigation_provider.dart';
import 'package:book_borrowing_app/core/widgets/lumen_floating_dock.dart';
import 'package:book_borrowing_app/core/widgets/lumen_widgets.dart';
import 'package:book_borrowing_app/features/books/screens/home_screen.dart';
import 'package:book_borrowing_app/features/orders/providers/borrow_bag_provider.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MainShellScreen extends ConsumerWidget {
  const MainShellScreen({super.key});

  static const _tabs = <Widget>[
    _PlaceholderTab(
      message: 'Your borrow bag and return dates will appear here.',
    ),
    _PlaceholderTab(
      message: 'Active orders and your borrow archive will appear here.',
    ),
    HomeScreen(),
    _PlaceholderTab(
      message: 'Lumen is keeping your saved reading shelf ready.',
    ),
    _PlaceholderTab(
      message: 'Profile, theme, and reading reports are on the way.',
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(bottomNavIndexProvider);
    final bagCount = ref.watch(borrowBagCountProvider);

    return Scaffold(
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
