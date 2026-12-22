import 'package:book_borrowing_app/core/network/api_client.dart';
import 'package:book_borrowing_app/features/books/models/book_model.dart';

class BookService {
  final ApiClient _apiClient;

  final bool useMock;

  BookService(this._apiClient, {this.useMock = false});

  Future<PaginatedBooks> fetchBooks({
    int page = 1,
    int perPage = 40,
    String category = 'All',
    String? search,
    bool? availableOnly,
  }) async {
    if (useMock) {
      return _mockFetchBooks(page: page, category: category, search: search);
    }

    final response = await _apiClient.dio.get(
      '/searchbooks',
      queryParameters: {
        'page': page,
        'per_page': perPage,
        if (category != 'All') 'genre': category,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        if (availableOnly != null) 'available': availableOnly ? 1 : 0,
      },
    );

    return PaginatedBooks.fromJson(
      response.data as Map<String, dynamic>,
      fallbackPage: page,
      perPage: perPage,
    );
  }

  Future<List<String>> fetchCategories() async {
    if (useMock) {
      await Future.delayed(const Duration(milliseconds: 150));
      return const [
        'All',
        'encyclopedia',
        'comedy',
        'adventure',
        'history',
        'other',
      ];
    }

    final response = await _apiClient.dio.get('/categories');
    final raw = response.data['data'] as List<dynamic>? ?? [];

    return ['All', ...raw.map((e) => e.toString())];
  }

  Future<BookModel> fetchBooksById(String bookId) async {
    if (useMock) {
      await Future.delayed(const Duration(milliseconds: 150));
      return _mockBooks.firstWhere(
        (element) => element.id == bookId,
        orElse: () => _mockBooks.first,
      );
    }

    final response = await _apiClient.dio.get('/getbook/$bookId');
    final data =
        response.data is Map<String, dynamic> &&
            response.data.containsKey('data')
        ? response.data['data'] as Map<String, dynamic>
        : response.data as Map<String, dynamic>;

    return BookModel.fromJson(data);
  }

  //mock
  Future<PaginatedBooks> _mockFetchBooks({
    required int page,
    required String category,
    String? search,
  }) async {
    await Future.delayed(const Duration(milliseconds: 250));

    final q = search?.trim().toLowerCase() ?? '';
    final filtered = _mockBooks.where((b) {
      final matchesCat = category == 'All' || b.category == category;
      final matchesQuery =
          q.isEmpty ||
          b.title.toLowerCase().contains(q) ||
          b.author.toLowerCase().contains(q) ||
          b.category.toLowerCase().contains(q);
      return matchesCat && matchesQuery;
    }).toList();

    return PaginatedBooks(
      books: filtered,
      currentPage: page,
      lastPage: 1,
      total: filtered.length,
    );
  }

  static const List<BookModel> _mockBooks = [
    BookModel(
      id: '1',
      title: 'Lanterns of the Old Quarter',
      author: 'Nadia Al-Mansour',
      category: 'Literature',
      numberOfPages: 150,
      availableQuantity: 4,
      coverUrl: 'https://www.papertrue.com/blog/wp-content/uploads/2023/11/461984.jpg',
      price: 3.50,
      description: 'A warm literary chronicle set among quiet stone courtyards, following a young archivist who restores forgotten family journals.',
    ),
    BookModel(
      id: '2',
      title: 'Orbit of Glass',
      author: 'Tariq Haddad',
      category: 'Sci-Fi',
      coverUrl: 'https://www.papertrue.com/blog/wp-content/uploads/2023/11/4.-Catch-22.jpg',
      numberOfPages: 122,
      availableQuantity: 6,
      price: 4.00,
      description: 'Aboard a solar-sail observatory orbiting a desert moon, an engineer decodes atmospheric echoes from a vanished expedition.',
    ),
    BookModel(
      id: '3',
      title: 'Crafted Systems',
      author: 'Rami Khoury',
      category: 'Tech',
      coverUrl: 'https://www.papertrue.com/blog/wp-content/uploads/2023/11/11The-Divine-Comedy-Book-Cover-400x600-1.jpg',
      numberOfPages: 333,
      availableQuantity: 3,
      price: 4.50,
      description: 'A practical engineering manual exploring clean separation of concerns, state orchestration, and resilient API architecture.',
    ),
    BookModel(
      id: '4',
      title: 'Notes on Quietude',
      author: 'Elena Vance',
      category: 'Philosophy',
      coverUrl: 'https://www.papertrue.com/blog/wp-content/uploads/2023/11/25masterandmargarita.jpg',
      availableQuantity: 5,
      numberOfPages: 612,
      price: 2.50,
      description: 'Collected notebooks examining patience, disciplined focus, and maintaining clarity amid fast-changing modern routines.',
    ),
    BookModel(
      id: '5',
      title: 'Caravans of Ink',
      author: 'Salim Barakat',
      category: 'History',
      coverUrl: 'https://www.papertrue.com/blog/wp-content/uploads/2023/11/16nightshift.jpg',
      availableQuantity: 2,
      numberOfPages: 431,
      price: 3.75,
      description: 'Traces the historic trade routes of papermakers, calligraphers, and traveling scholars across ancient Mediterranean cities.',
    ),
    BookModel(
      id: '6',
      title: 'The Stoic Compass',
      author: 'Marcus Valerius',
      category: 'Philosophy',
      availableQuantity: 0,
      numberOfPages: 555,
      price: 2.00,
      coverUrl: 'https://www.papertrue.com/blog/wp-content/uploads/2023/11/19teaspoonofearthandsea.jpg',
      description: 'A concise field guide to everyday resilience, separating deliberate action from external noise through short daily exercises.',
    ),
  ];
}
