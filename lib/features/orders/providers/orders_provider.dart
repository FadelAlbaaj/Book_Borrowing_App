import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:book_borrowing_app/features/orders/models/borrow_order.dart';

class OrdersNotifier extends Notifier<List<BorrowOrder>> {
  @override
  List<BorrowOrder> build() {
    return [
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
  }

  void addOrder(BorrowOrder order) {
    state = [order, ...state];
  }
}

final ordersProvider = NotifierProvider<OrdersNotifier, List<BorrowOrder>>(
  OrdersNotifier.new,
);