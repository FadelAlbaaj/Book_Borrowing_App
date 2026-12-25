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
    final ordersAsync = ref.watch(ordersProvider);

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
                  color: cs.secondaryContainer,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: cs.outlineVariant),
                ),
                child: TabBar(
                  dividerColor: Colors.transparent,
                  indicatorSize: TabBarIndicatorSize.tab,
                  indicator: BoxDecoration(
                    color: cs.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  labelColor: cs.onPrimary,
                  unselectedLabelColor: cs.onSecondaryContainer,
                  tabs: const [
                    Tab(text: 'Active Orders'),
                    Tab(text: 'Borrow Archive'),
                  ],
                ),
              ),
            ),
          ),
        ),

        body: ordersAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),

          error: (error, stackTrace) => _buildErrorView(context, ref, error),

          data: (orders) {
            final activeOrders = orders
                .where((order) => !order.isArchived)
                .toList();

            final archivedOrders = orders
                .where((order) => order.isArchived)
                .toList();

            return TabBarView(
              children: [
                _buildOrdersList(
                  activeOrders,
                  emptyText: 'No active orders',
                  bottomSpace: bottomSpace,
                  onRefresh: () => ref.read(ordersProvider.notifier).refresh(),
                ),
                _buildOrdersList(
                  archivedOrders,
                  emptyText: 'No archived orders',
                  bottomSpace: bottomSpace,
                  onRefresh: () => ref.read(ordersProvider.notifier).refresh(),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildErrorView(BuildContext context, WidgetRef ref, Object error) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_rounded, size: 48, color: cs.error),
            const SizedBox(height: 16),
            Text('Could not load orders', style: textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              textAlign: TextAlign.center,
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () => ref.read(ordersProvider.notifier).refresh(),
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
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
    required Future<void> Function() onRefresh,
  }) {
    if (orders.isEmpty) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomSpace),
          children: [
            SizedBox(
              height: 250,
              child: Center(child: LumenStatusView(message: emptyText)),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomSpace),
        itemCount: orders.length,
        itemBuilder: (context, index) {
          return OrderCard(order: orders[index]);
        },
      ),
    );
  }
}
