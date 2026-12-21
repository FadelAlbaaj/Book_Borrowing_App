import 'package:book_borrowing_app/features/bag/models/bag_item.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:book_borrowing_app/features/orders/models/borrow_order.dart';

class OrdersNotifier extends Notifier<List<BorrowOrder>> {
  int _nextOrderNumber = 2042;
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
        books: [
          OrderBookEntry(
            title: 'Notes on Quietude',
            returnDate: DateTime(2026, 12, 5),
            bookId: 'gdfoingoer',
          ),
          OrderBookEntry(
            title: 'Crafted Systems',
            returnDate: DateTime(2026, 12, 12),
            bookId: 'oisancoins',
          ),
        ],
        createdAt: DateTime(2026, 12, 1),
      ),
      BorrowOrder(
        id: '#2019',
        totalFee: 3.50,
        isPaid: true,
        location: 'Jaramana, Rif Dimashq — Building 12',
        paymentMethod: 'Cash on Delivery',
        stage: OrderStage.received,
        books: [
          OrderBookEntry(
            title: 'Lanterns of the Old Quarter',
            returnDate: DateTime(2026, 11, 20),
            bookId: 'dopasomwda',
          ),
        ],
        createdAt: DateTime(2026, 11, 10),
      ),
    ];
  }

  BorrowOrder createOrder({
    required List<BagItem> items,
    required String location,
    required String paymentMethod,
  }) {
    final totalFee = items.fold<double>(
      0.0,
      (sum, item) => sum + item.book.price,
    );

    final newOrder = BorrowOrder(
      id: '#${_nextOrderNumber++}',
      totalFee: totalFee,
      isPaid: paymentMethod == 'Syriatel Cash',
      location: location.trim(),
      paymentMethod: paymentMethod,
      stage: OrderStage.preparing,
      createdAt: DateTime.now(),
      books: items
          .map(
            (item) => OrderBookEntry(
              title: item.book.title,
              returnDate: item.returnDate,
              bookId: item.book.id,
            ),
          )
          .toList(),
    );

    state = [newOrder, ...state];
    return newOrder;
  }
}

final ordersProvider = NotifierProvider<OrdersNotifier, List<BorrowOrder>>(
  OrdersNotifier.new,
);
