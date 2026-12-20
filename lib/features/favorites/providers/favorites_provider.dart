//temporary RIDA

import 'package:book_borrowing_app/features/books/models/book_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LocalFavoritesNotifier extends Notifier<Map<String, BookModel>> {
  @override
  Map<String, BookModel> build() => {};

  void toggle(BookModel book) {
    final next = {...state};
    next.containsKey(book.id) ? next.remove(book.id) : next[book.id] = book;
    state = next;
  }
}

final localFavoritesProvider =
    NotifierProvider<LocalFavoritesNotifier, Map<String, BookModel>>(
      LocalFavoritesNotifier.new,
    );
