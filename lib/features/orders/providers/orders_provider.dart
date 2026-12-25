
import 'package:book_borrowing_app/core/network/api_client.dart';
import 'package:book_borrowing_app/features/bag/models/bag_item.dart';
import 'package:book_borrowing_app/features/orders/models/borrow_order.dart';
import 'package:book_borrowing_app/features/orders/services/orders_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final ordersServiceProvider = Provider<OrdersService>((ref) {
  return OrdersService(ref.read(apiClientProvider));
});

class OrdersNotifier extends AsyncNotifier<List<BorrowOrder>> {
  @override
  Future<List<BorrowOrder>> build() async {
    return ref.read(ordersServiceProvider).fetchOrders();
  }

  /// Create an order on the Laravel backend.
  Future<BorrowOrder> createOrder({
    required List<BagItem> items,
    required String location,
    required DateTime dueDate,
  }) async {
    final newOrder = await ref.read(ordersServiceProvider).createOrder(
          items: items,
          location: location,
          dueDate: dueDate,
        );

    final currentOrders = state.asData?.value ?? [];

    state = AsyncData([
      newOrder,
      ...currentOrders,
    ]);

    return newOrder;
  }

  /// Reload orders from the backend.
  Future<void> refresh() async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(
      () => ref.read(ordersServiceProvider).fetchOrders(),
    );
  }
}

final ordersProvider =
    AsyncNotifierProvider<OrdersNotifier, List<BorrowOrder>>(
  OrdersNotifier.new,
);
