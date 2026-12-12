//temporary RIDA

import 'package:flutter_riverpod/flutter_riverpod.dart';

class LocalFavoritesNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => {'1', '4'};

  void toggle(String bookId) {
    final next = {...state};
    next.contains(bookId) ? next.remove(bookId) : next.add(bookId);
    state = next;
  }
}

final localFavoritesProvider =
    NotifierProvider<LocalFavoritesNotifier, Set<String>>(
      LocalFavoritesNotifier.new,
    );
