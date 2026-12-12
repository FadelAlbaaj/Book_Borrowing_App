import 'package:book_borrowing_app/features/books/models/book.dart';

class BagItem {
  final Book book;
  DateTime returnDate;

  BagItem({
    required this.book,
    required this.returnDate,
  });
}