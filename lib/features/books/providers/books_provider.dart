import 'package:book_borrowing_app/core/network/api_client.dart';
import 'package:book_borrowing_app/features/books/models/book_model.dart';
import 'package:book_borrowing_app/features/books/services/book_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final bookServiceProvider = Provider((ref) {
  return BookService(ref.read(apiClientProvider), useMock: true);
});

final categoriesProvider = FutureProvider<List<String>>((ref) {
  return ref.read(bookServiceProvider).fetchCategories();
});

class BooksState {
  final List<BookModel> books;
  final int currentPage;
  final int lastPage;
  final String selectedCategory;
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;

  const BooksState({
    this.books = const [],
    this.currentPage = 0,
    this.lastPage = 1,
    this.selectedCategory = 'All',
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
  });

  bool get hasMore => currentPage < lastPage;

  BooksState copyWith({
    List<BookModel>? books,
    int? currentPage,
    int? lastPage,
    String? selectedCategory,
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
  }) {
    return BooksState(
      books: books ?? this.books,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: error,
    );
  }
}

class BooksNotifier extends Notifier<BooksState> {
  @override
  BooksState build() {
    Future.microtask(() => loadInitial());
    return const BooksState(isLoading: true);
  }

  Future<void> loadInitial({String? category}) async {
    final targetCat = category ?? state.selectedCategory;
    state = state.copyWith(
      isLoading: true,
      selectedCategory: targetCat,
      books: [],
      currentPage: 0,
      error: null,
    );

    try {
      final result = await ref
          .read(bookServiceProvider)
          .fetchBooks(page: 1, category: targetCat);

      state = state.copyWith(
        books: result.books,
        currentPage: result.currentPage,
        lastPage: result.lastPage,
        isLoading: false,
      );
    } catch (e) {
      //debugPrint('loadInitial error: $e\n$st');
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadNextPage() async {
    if (state.isLoading || state.isLoadingMore || !state.hasMore) return;

    state = state.copyWith(isLoadingMore: true);
    try {
      final result = await ref
          .read(bookServiceProvider)
          .fetchBooks(
            page: state.currentPage + 1,
            category: state.selectedCategory,
          );

      state = state.copyWith(
        books: [...state.books, ...result.books],
        currentPage: result.currentPage,
        lastPage: result.lastPage,
        isLoadingMore: false,
      );
    } catch (e) {
      state = state.copyWith(isLoadingMore: false, error: e.toString());
    }
  }
}

final booksProvider = NotifierProvider<BooksNotifier, BooksState>(
  BooksNotifier.new,
);
