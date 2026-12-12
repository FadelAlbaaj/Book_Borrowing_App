import 'package:flutter/material.dart';
import 'package:book_borrowing_app/core/constants/app_colors.dart';
import 'package:book_borrowing_app/features/orders/models/borrow_order.dart';
import 'package:book_borrowing_app/features/orders/widgets/order_card.dart';
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final List<BorrowOrder> _orders = [
    BorrowOrder(
      id: '#2041',
      totalFee: 7.00,
      isPaid: true,
      location: 'Jaramana, Main St',
      paymentMethod: 'Syriatel Cash',
      stage: OrderStage.shipped,
      isArchived: false,
      books: [
        OrderBookEntry(
          title: 'Notes on Quietude',
          returnDate: DateTime(2026, 12, 5),
        ),
        OrderBookEntry(
          title: 'Crafted Systems',
          returnDate: DateTime(2026, 12, 12),
        ),
      ],
    ),
    BorrowOrder(
      id: '#2019',
      totalFee: 3.50,
      isPaid: true,
      location: 'Jaramana, Rif Dimashq — Building 12',
      paymentMethod: 'Cash on Delivery',
      stage: OrderStage.received,
      isArchived: true,
      books: [
        OrderBookEntry(
          title: 'Lanterns of the Old Quarter',
          returnDate: DateTime(2026, 11, 20),
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final activeOrders = _orders.where((o) => !o.isArchived).toList();
    final archivedOrders = _orders.where((o) => o.isArchived).toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Orders'),
          actions: [
            IconButton(
              onPressed: () {},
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
                  color: AppColors.secondary,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: TabBar(
                  dividerColor: Colors.transparent,
                  indicatorSize: TabBarIndicatorSize.tab,
                  indicator: BoxDecoration(
                    color: Theme.of(context).colorScheme.onPrimary,
                    borderRadius: BorderRadius.circular(10),
                  ),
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
            _buildOrdersList(activeOrders, emptyText: 'No active orders'),
            _buildOrdersList(archivedOrders, emptyText: 'No archived orders'),
          ],
        ),
      ),
    );
  }

  Widget _buildOrdersList(
    List<BorrowOrder> orders, {
    required String emptyText,
  }) {
    if (orders.isEmpty) {
      return Center(child: Text(emptyText));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
       return OrderCard(order: order);
      },
    );
  }
}