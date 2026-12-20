import 'package:book_borrowing_app/features/books/models/book_model.dart';

class BagItem {
  final BookModel book;
  final DateTime returnDate;

  const BagItem({required this.book, required this.returnDate});

  BagItem copyWith({DateTime? returnDate}) =>
      BagItem(book: book, returnDate: returnDate ?? this.returnDate);
}