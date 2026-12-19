import 'package:book_borrowing_app/features/books/models/book_model.dart';

class BagItem {
  final BookModel book;
  DateTime returnDate;

  BagItem({
    required this.book,
    required this.returnDate,
  });
}