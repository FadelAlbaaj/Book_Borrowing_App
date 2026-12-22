import 'package:book_borrowing_app/core/widgets/lumen_floating_dock.dart';
import 'package:book_borrowing_app/core/widgets/lumen_widgets.dart';
import 'package:book_borrowing_app/features/orders/models/borrow_order.dart';
import 'package:book_borrowing_app/features/orders/providers/orders_provider.dart';
import 'package:book_borrowing_app/features/orders/widgets/order_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final orders = ref.watch(ordersProvider);
    final activeOrders = orders.where((o) => !o.isArchived).toList();
    final archivedOrders = orders.where((o) => o.isArchived).toList();
    final bottomSpace =
        MediaQuery.paddingOf(context).bottom + LumenFloatingDock.dockHeight;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Orders'),
          actions: [
            IconButton(
              onPressed: () => showLumenSnackBar(
                context,
                message: 'Reading reports are coming soon.',
                icon: Icons.bar_chart_rounded,
              ),
              icon: const Icon(Icons.bar_chart_rounded),
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(55),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: cs.secondaryContainer, // #FFE3B3 in light, 16% #FFE3B3 in dark
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: cs.outlineVariant,
                  ), // optional subtle edge
                ),
                child: TabBar(
                  dividerColor: Colors.transparent,
                  indicatorSize: TabBarIndicatorSize.tab,
                  indicator: BoxDecoration(
                    color: cs.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  labelColor: cs.onPrimary,
                  unselectedLabelColor: cs.onSecondaryContainer, // dark ink in light, warm apricot in dark
                  tabs: const [
                    Tab(text: 'Active Orders'),
                    Tab(text: 'Borrow Archive'),
                  ],
                ),
              ),
            ),
          ),
        ),
        body: TabBarView(
          children: [
            _buildOrdersList(
              activeOrders,
              emptyText: 'No active orders',
              bottomSpace: bottomSpace,
            ),
            _buildOrdersList(
              archivedOrders,
              emptyText: 'No archived orders',
              bottomSpace: bottomSpace,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrdersList(
    List<BorrowOrder> orders, {
    required String emptyText,
    required double bottomSpace,
  }) {
    if (orders.isEmpty) {
      return LumenStatusView(message: emptyText);
    }

    return ListView.builder(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomSpace),
      itemCount: orders.length,
      itemBuilder: (context, index) => OrderCard(order: orders[index]),
    );
  }
}
