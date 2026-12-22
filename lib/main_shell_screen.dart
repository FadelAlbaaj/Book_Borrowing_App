import 'package:book_borrowing_app/core/navigation/navigation_provider.dart';
import 'package:book_borrowing_app/core/widgets/lumen_floating_dock.dart';
import 'package:book_borrowing_app/features/bag/providers/borrow_bag_provider.dart';
import 'package:book_borrowing_app/features/bag/screens/borrow_bag_screen.dart';
import 'package:book_borrowing_app/features/books/screens/home_screen.dart';
import 'package:book_borrowing_app/features/favorites/screens/favorites_screen.dart';
import 'package:book_borrowing_app/features/orders/screens/orders_screen.dart';
import 'package:book_borrowing_app/features/profile/screens/profile_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MainShellScreen extends ConsumerWidget {
  const MainShellScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(bottomNavIndexProvider);
    final bagCount = ref.watch(borrowBagCountProvider);

    final tabs = <Widget>[
      const BorrowBagScreen(), // 0: Bag
      const OrdersScreen(), // 1: Orders
      const HomeScreen(), // 2: Home (center)
      const FavoritesScreen(), // 3: Favorites
      const ProfileScreen(), // 4: Profile
    ];

    return Scaffold(
      resizeToAvoidBottomInset: false,
      extendBody: true,
      body: IndexedStack(index: currentIndex, children: tabs),
      bottomNavigationBar: LumenFloatingDock(
        currentIndex: currentIndex,
        borrowBagCount: bagCount,
        onTabSelected: (index) =>
            ref.read(bottomNavIndexProvider.notifier).setIndex(index),
      ),
    );
  }
<<<<<<< HEAD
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
=======
}
>>>>>>> 2e85831 (chore: auth cleanup, theme preload, ApiClient, navigatorKey, firebase init)
