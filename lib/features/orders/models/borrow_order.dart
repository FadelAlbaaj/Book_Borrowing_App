enum OrderStage {
  preparing('Preparing'),
  shipped('Shipped'),
  received('Received'),
  closed('Archived'),
  canceled('Canceled'),
  unknown('Unknown');

  final String label;
  const OrderStage(this.label);

  static OrderStage fromApi(Object? value) {
    switch (value?.toString().trim().toLowerCase().replaceAll('_', '-')) {
      case 'pending':
        return OrderStage.preparing;
      case 'waiting-delivery':
        return OrderStage.shipped;
      case 'delivered':
        return OrderStage.received;
      case 'closed':
        return OrderStage.closed;
      case 'canceled':
      case 'cancelled':
        return OrderStage.canceled;
      default:
        return OrderStage.unknown;
    }
  }
}

class OrderBookEntry {
  final String title;
  final DateTime returnDate;
  final String bookId;
  final int copies;
  final String? bookState;

  const OrderBookEntry({
    required this.title,
    required this.returnDate,
    required this.bookId,
    this.copies = 1,
    this.bookState,
  });

  factory OrderBookEntry.fromJson(
    Map<String, dynamic> json, {
    required DateTime dueDate,
    Map<String, String> fallbackTitles = const {},
  }) {
    final rawBook = json['book'];
    final book = rawBook is Map
        ? Map<String, dynamic>.from(rawBook)
        : <String, dynamic>{};

    final bookId = (json['book_id'] ?? book['id'] ?? json['id'] ?? '')
        .toString();

    final rawTitle = json['title'] ?? book['title'] ?? fallbackTitles[bookId];

    final parsedCopies = int.tryParse('${json['copies'] ?? 1}') ?? 1;

    return OrderBookEntry(
      title: rawTitle?.toString().trim().isNotEmpty == true
          ? rawTitle.toString()
          : 'Book #$bookId',
      returnDate: dueDate,
      bookId: bookId,
      copies: parsedCopies > 0 ? parsedCopies : 1,
      bookState: json['book_state']?.toString(),
    );
  }
}

class BorrowOrder {
  final String id;
  final double totalFee;
  final double penalty;
  final bool isPaid;
  final List<OrderBookEntry> books;
  final String location;
  final String paymentMethod;
  final OrderStage stage;
  final DateTime createdAt;

  // Return date belongs to the entire order.
  final DateTime dueDate;

  const BorrowOrder({
    required this.id,
    required this.totalFee,
    required this.isPaid,
    required this.books,
    required this.location,
    required this.paymentMethod,
    required this.stage,
    required this.createdAt,
    DateTime? dueDate,
    this.penalty = 0,
  }) : dueDate = dueDate ?? createdAt;

  bool get isArchived => stage == OrderStage.closed;

  bool get isCanceled => stage == OrderStage.canceled;

  bool get canCancel =>
      stage == OrderStage.preparing || stage == OrderStage.shipped;

  factory BorrowOrder.fromJson(
    Map<String, dynamic> json, {
    Map<String, String> fallbackTitles = const {},
  }) {
    final createdAt =
        _parseDate(json['placed_on'] ?? json['created_at']) ?? DateTime.now();

    final dueDate = _parseDate(json['due_date']) ?? createdAt;

    final rawDetails =
        json['details'] ?? json['order_details'] ?? json['books'];

    final books = rawDetails is List
        ? rawDetails
              .whereType<Map>()
              .map(
                (item) => OrderBookEntry.fromJson(
                  Map<String, dynamic>.from(item),
                  dueDate: dueDate,
                  fallbackTitles: fallbackTitles,
                ),
              )
              .toList()
        : <OrderBookEntry>[];

    final rawId = (json['id'] ?? '').toString();

    final rawPaid = json['is_paid'] ?? json['paid'];
    final isPaid =
        rawPaid == true || rawPaid == 1 || rawPaid?.toString() == '1';

    return BorrowOrder(
      id: rawId.startsWith('#') ? rawId : '#$rawId',
      totalFee: double.tryParse('${json['total'] ?? 0}') ?? 0,
      penalty: double.tryParse('${json['penalty'] ?? 0}') ?? 0,
      isPaid: isPaid,
      books: books,
      location: (json['delivery_location'] ?? '').toString(),
      paymentMethod: 'Cash',
      stage: OrderStage.fromApi(json['status']),
      createdAt: createdAt,
      dueDate: dueDate,
    );
  }

  static DateTime? _parseDate(Object? value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  BorrowOrder copyWith({
    bool? isPaid,
    OrderStage? stage,
    List<OrderBookEntry>? books,
    DateTime? dueDate,
    double? penalty,
  }) {
    return BorrowOrder(
      id: id,
      totalFee: totalFee,
      penalty: penalty ?? this.penalty,
      isPaid: isPaid ?? this.isPaid,
      books: books ?? this.books,
      location: location,
      paymentMethod: paymentMethod,
      stage: stage ?? this.stage,
      createdAt: createdAt,
      dueDate: dueDate ?? this.dueDate,
    );
  }
}
