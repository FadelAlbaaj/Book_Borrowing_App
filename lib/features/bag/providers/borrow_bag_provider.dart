import 'package:book_borrowing_app/features/bag/models/bag_item.dart';
import 'package:book_borrowing_app/features/books/models/book_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BorrowBagNotifier extends Notifier<List<BagItem>> {
  @override
  List<BagItem> build() {
    // بيانات تجريبية مؤقتة للاختبار
    return [
      BagItem(
        book: const BookModel(
          id: '1',
          title: 'Lanterns of the Old Quarter',
          author: 'Nadia Al-Mansour',
          category: 'Literature',
          availableQuantity: 4,
          price: 3.50,
          description: 'Sample book',
        ),
        returnDate: DateTime.now().add(const Duration(days: 14)),
      ),
    ];
  }

  void removeAt(int index) {
    if (index < 0 || index >= state.length) return;
    state = [...state]..removeAt(index);
  }
  
  void updateReturnDate(int index, DateTime date) {
    if (index < 0 || index >= state.length) return;
    state = [
      for (int i = 0; i < state.length; i++)
        if (i == index) state[i].copyWith(returnDate: date) else state[i],
    ];
  }

  void clear() => state = [];

  void addItem(BookModel book) {
    // منع تكرار نفس الكتاب
    if (state.any((item) => item.book.id == book.id)) return;

    state = [
      ...state,
      BagItem(
        book: book,
        returnDate: DateTime.now().add(const Duration(days: 14)),
      ),
    ];
  }
}

final borrowBagProvider = NotifierProvider<BorrowBagNotifier, List<BagItem>>(
  BorrowBagNotifier.new,
);

final borrowBagCountProvider = Provider<int>(
  (ref) => ref.watch(borrowBagProvider).length,
);
