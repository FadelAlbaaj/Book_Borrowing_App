import 'dart:async';

import 'package:book_borrowing_app/core/network/api_client.dart';
import 'package:book_borrowing_app/features/books/models/book_model.dart';
import 'package:book_borrowing_app/features/books/services/book_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final bookServiceProvider = Provider((ref) {
  return BookService(ref.read(apiClientProvider), useMock: false);
});

final categoriesProvider = FutureProvider<List<String>>((ref) {
  return ref.read(bookServiceProvider).fetchCategories();
});

final bookDetailsProvider = FutureProvider.autoDispose
    .family<BookModel, String>((ref, bookId) {
      return ref.read(bookServiceProvider).fetchBooksById(bookId);
    });

class BooksState {
  final List<BookModel> books;
  final int currentPage;
  final int lastPage;
  final String selectedCategory;
  final String query;
  final bool availableOnly;
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;
  final int? total;

  const BooksState({
    this.books = const [],
    this.currentPage = 0,
    this.lastPage = 1,
    this.selectedCategory = 'All',
    this.query = '',
    this.availableOnly = false,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
    this.total,
  });

  bool get hasMore => currentPage < lastPage;

  bool get hasActiveFilters =>
      query.trim().isNotEmpty || selectedCategory != 'All' || availableOnly;

  BooksState copyWith({
    List<BookModel>? books,
    int? currentPage,
    int? lastPage,
    String? selectedCategory,
    String? query,
    bool? availableOnly,
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
    bool clearError = false,
    int? total,
    bool clearTotal = false,
  }) {
    return BooksState(
      books: books ?? this.books,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      query: query ?? this.query,
      availableOnly: availableOnly ?? this.availableOnly,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: clearError ? null : (error ?? this.error),
      total: clearTotal ? null : (total ?? this.total),
    );
  }
}

class BooksNotifier extends Notifier<BooksState> {
  Timer? _debounce;
  int _requestId = 0;

  @override
  BooksState build() {
    ref.onDispose(() => _debounce?.cancel());
    Future.microtask(() => loadInitial());
    return const BooksState(isLoading: true);
  }

  void onQueryChanged(String value) {
    state = state.copyWith(query: value);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), loadInitial);
  }

  void submitNow() {
    _debounce?.cancel();
    loadInitial();
  }

  void selectCategory(String category) {
    if (category == state.selectedCategory) return;
    _debounce?.cancel();
    loadInitial(category: category);
  }

  void toggleAvailableOnly() {
    _debounce?.cancel();
    state = state.copyWith(availableOnly: !state.availableOnly);
    loadInitial();
  }

  void resetFilters() {
    _debounce?.cancel();
    state = state.copyWith(
      query: '',
      selectedCategory: 'All',
      availableOnly: false,
      clearError: true,
    );
    loadInitial(category: 'All');
  }

  Future<void> loadInitial({String? category}) async {
    final requestId = ++_requestId;
    final targetCat = category ?? state.selectedCategory;

    state = state.copyWith(
      isLoading: true,
      isLoadingMore: false,
      selectedCategory: targetCat,
      books: const [],
      currentPage: 0,
      clearError: true,
      clearTotal: true,
    );

    try {
      final result = await ref
          .read(bookServiceProvider)
          .fetchBooks(
            page: 1,
            category: targetCat,
            search: state.query,
            availableOnly: state.availableOnly ? true : null,
          );

      if (requestId != _requestId) return;

      state = state.copyWith(
        books: result.books,
        currentPage: result.currentPage,
        lastPage: result.lastPage,
        total: result.total,
        isLoading: false,
      );
    } catch (e) {
      if (requestId != _requestId) return;
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadNextPage() async {
    if (state.isLoading || state.isLoadingMore || !state.hasMore) return;

    final requestId = _requestId;
    state = state.copyWith(isLoadingMore: true, clearError: true);

    try {
      final result = await ref
          .read(bookServiceProvider)
          .fetchBooks(
            page: state.currentPage + 1,
            category: state.selectedCategory,
            search: state.query,
            availableOnly: state.availableOnly ? true : null,
          );

      if (requestId != _requestId) return;

      state = state.copyWith(
        books: [...state.books, ...result.books],
        currentPage: result.currentPage,
        lastPage: result.lastPage,
        total: result.total ?? state.total,
        isLoadingMore: false,
      );
    } catch (e) {
      if (requestId != _requestId) return;
      state = state.copyWith(isLoadingMore: false, error: e.toString());
    }
  }
}

final booksProvider = NotifierProvider<BooksNotifier, BooksState>(
  BooksNotifier.new,
);
// Auto-disposed instance for SearchScreen
final searchBooksProvider =
    NotifierProvider.autoDispose<BooksNotifier, BooksState>(BooksNotifier.new);
