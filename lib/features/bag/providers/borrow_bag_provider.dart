import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:book_borrowing_app/core/constants/app_colors.dart';
import 'package:book_borrowing_app/features/bag/models/bag_item.dart';
import 'package:book_borrowing_app/features/books/models/book.dart';
import 'package:book_borrowing_app/features/orders/providers/borrow_bag_provider.dart';

class BorrowBagNotifier extends Notifier<List<BagItem>> {
  @override
  List<BagItem> build() {
    final initialItems = [
      BagItem(
        book: Book(
          id: 1,
          title: 'Lanterns of the Old Quarter',
          author: 'Nadia Al-Mansour',
          category: 'Literature',
          price: 3.50,
          stockLeft: 4,
          colorCover: AppColors.primary,
        ),
        returnDate: DateTime(2026, 12, 17),
      ),
    ];

    // مزامنة العداد الأولي في Provider زميلك
    Future.microtask(() {
      ref.read(borrowBagCountProvider.notifier).setCount(initialItems.length);
    });

    return initialItems;
  }

  void _syncCount(int count) {
    ref.read(borrowBagCountProvider.notifier).setCount(count);
  }

  void removeAt(int index) {
    if (index < 0 || index >= state.length) return;
    final next = [...state]..removeAt(index);
    state = next;
    _syncCount(next.length);
  }

  void updateReturnDate(int index, DateTime date) {
    if (index < 0 || index >= state.length) return;
    final next = [...state];
    next[index].returnDate = date;
    state = next;
  }

  void clear() {
    state = [];
    _syncCount(0);
  }
  void addItem(Book book) {
  // منع تكرار نفس الكتاب 
  if (state.any((item) => item.book.id == book.id)) return;

  final next = [
    ...state,
    BagItem(
      book: book,
      returnDate: DateTime.now().add(const Duration(days: 14)),
    ),
  ];
  state = next;
  _syncCount(next.length);
}
}

final borrowBagProvider = NotifierProvider<BorrowBagNotifier, List<BagItem>>(
  BorrowBagNotifier.new,
);