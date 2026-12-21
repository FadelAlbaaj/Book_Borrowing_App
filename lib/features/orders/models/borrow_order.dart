enum OrderStage {
  preparing('Preparing'),
  shipped('Shipped'),
  received('Received');

  final String label;
  const OrderStage(this.label);
}

class OrderBookEntry {
  final String title;
  final DateTime returnDate;
  final String bookId;

  const OrderBookEntry({
    required this.title,
    required this.returnDate,
    required this.bookId,
  });
}

class BorrowOrder {
  final String id;
  final double totalFee;
  final bool isPaid;
  final List<OrderBookEntry> books;
  final String location;
  final String paymentMethod;
  final OrderStage stage;
  final DateTime createdAt;

  const BorrowOrder({
    required this.id,
    required this.totalFee,
    required this.isPaid,
    required this.books,
    required this.location,
    required this.paymentMethod,
    required this.stage,
    required this.createdAt,
  });

  bool get isArchived => stage == OrderStage.received;

  BorrowOrder copyWith({bool? isPaid, OrderStage? stage}) {
    return BorrowOrder(
      id: id,
      totalFee: totalFee,
      isPaid: isPaid ?? this.isPaid,
      books: books,
      location: location,
      paymentMethod: paymentMethod,
      stage: stage ?? this.stage,
      createdAt: createdAt,
    );
  }
}
