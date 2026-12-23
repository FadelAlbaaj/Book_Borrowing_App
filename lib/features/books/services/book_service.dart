import 'package:book_borrowing_app/core/network/api_client.dart';
import 'package:book_borrowing_app/features/books/models/book_model.dart';

class BookService {
  final ApiClient _apiClient;
  final bool useMock;

  BookService(this._apiClient, {this.useMock = false});

  Future<PaginatedBooks> fetchBooks({
    int page = 1,
    int perPage = 30, //test
    String category = 'All',
    String? search,
    bool? availableOnly,
  }) async {
    //test loading
    // if (page > 1) {
    //   await Future.delayed(const Duration(seconds: 1));
    // }
    if (useMock) {
      return _mockFetchBooks(
        page: page,
        category: category,
        search: search,
        availableOnly: availableOnly,
      );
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
      await Future.delayed(const Duration(milliseconds: 120));
      return const [
        'All',
        'Literature',
        'Sci-Fi',
        'Mystery',
        'Non-Fiction',
        'Tech',
      ];
    }

    final response = await _apiClient.dio.get('/categories');
    final raw = response.data['data'] as List<dynamic>? ?? [];

    return ['All', ...raw.map((e) => e.toString())];
  }

  Future<BookModel> fetchBooksById(String bookId) async {
    if (useMock) {
      await Future.delayed(const Duration(milliseconds: 120));
      return mockBooks.firstWhere(
        (element) => element.id == bookId,
        orElse: () => mockBooks.first,
      );
    }

    final response = await _apiClient.dio.get('/getbook/$bookId');
    final data = response.data['data'] as Map<String, dynamic>;

    return BookModel.fromJson(data);
  }

  Future<PaginatedBooks> _mockFetchBooks({
    required int page,
    required String category,
    String? search,
    bool? availableOnly,
  }) async {
    await Future.delayed(const Duration(milliseconds: 220));

    final q = search?.trim().toLowerCase() ?? '';
    final targetCat = category.toLowerCase();

    final filtered = mockBooks.where((b) {
      final matchesCat =
          targetCat == 'all' || b.category.toLowerCase() == targetCat;
      final matchesQuery =
          q.isEmpty ||
          b.title.toLowerCase().contains(q) ||
          b.author.toLowerCase().contains(q) ||
          b.category.toLowerCase().contains(q);
      final matchesStock = availableOnly != true || b.availableQuantity > 0;
      return matchesCat && matchesQuery && matchesStock;
    }).toList();

    return PaginatedBooks(
      books: filtered,
      currentPage: page,
      lastPage: 1,
      total: filtered.length,
    );
  }

  static const List<BookModel> mockBooks = [
    BookModel(
      id: '1',
      title: '1984',
      author: 'George Orwell',
      category: 'Literature',
      numberOfPages: 328,
      availableQuantity: 5,
      price: 3.00,
      coverUrl: 'https://covers.openlibrary.org/b/isbn/9780451524935-L.jpg',
      description: 'In a totalitarian future ruled by Big Brother and perpetual surveillance, Winston Smith risks everything to preserve truth, memory, and personal freedom.',
    ),
    BookModel(
      id: '2',
      title: 'The Great Gatsby',
      author: 'F. Scott Fitzgerald',
      category: 'Literature',
      numberOfPages: 180,
      availableQuantity: 4,
      price: 2.50,
      coverUrl: 'https://covers.openlibrary.org/b/isbn/9780743273565-L.jpg',
      description: 'Set on Long Island during the Jazz Age, Nick Carraway witnesses the glittering parties, ambition, and tragic obsession of millionaire Jay Gatsby.',
    ),
    BookModel(
      id: '3',
      title: 'The Alchemist',
      author: 'Paulo Coelho',
      category: 'Literature',
      numberOfPages: 208,
      availableQuantity: 6,
      price: 3.25,
      coverUrl: 'https://covers.openlibrary.org/b/isbn/9780062315007-L.jpg',
      description: 'An Andalusian shepherd boy named Santiago journeys across the desert to the Egyptian pyramids in search of treasure, discovering purpose and wisdom along the way.',
    ),
    BookModel(
      id: '4',
      title: 'The Hobbit',
      author: 'J.R.R. Tolkien',
      category: 'Literature',
      numberOfPages: 300,
      availableQuantity: 3,
      price: 3.75,
      coverUrl: 'https://covers.openlibrary.org/b/isbn/9780547928227-L.jpg',
      description: 'Bilbo Baggins is swept out of his comfortable hobbit-hole by Gandalf and thirteen dwarves on a perilous quest to reclaim the Lonely Mountain from the dragon Smaug.',
    ),
    BookModel(
      id: '5',
      title: 'Dune',
      author: 'Frank Herbert',
      category: 'Sci-Fi',
      numberOfPages: 535,
      availableQuantity: 4,
      price: 4.50,
      coverUrl: 'https://covers.openlibrary.org/b/isbn/9780441172719-L.jpg',
      description: 'On the desert planet Arrakis, young Paul Atreides navigates imperial intrigue, prophecy, and survival over the universe\'s most valuable resource: melange.',
    ),
    BookModel(
      id: '6',
      title: 'Project Hail Mary',
      author: 'Andy Weir',
      category: 'Sci-Fi',
      numberOfPages: 496,
      availableQuantity: 3,
      price: 4.25,
      coverUrl: 'https://covers.openlibrary.org/b/isbn/9780593135204-L.jpg',
      description: 'Ryland Grace wakes up alone aboard a deep-space ship with no memory of his mission—and must use science and an unexpected ally to save Earth from extinction.',
    ),
    BookModel(
      id: '7',
      title: 'The Martian',
      author: 'Andy Weir',
      category: 'Sci-Fi',
      numberOfPages: 388,
      availableQuantity: 0,
      price: 3.50,
      coverUrl: 'https://covers.openlibrary.org/b/isbn/9780553418026-L.jpg',
      description: 'Stranded alone on Mars after a dust storm forces his crew to evacuate, astronaut Mark Watney relies on engineering, botany, and dark humor to stay alive.',
    ),
    BookModel(
      id: '8',
      title: 'The Silent Patient',
      author: 'Alex Michaelides',
      category: 'Mystery',
      numberOfPages: 336,
      availableQuantity: 5,
      price: 3.75,
      coverUrl: 'https://covers.openlibrary.org/b/isbn/9781250301697-L.jpg',
      description: 'Famous painter Alicia Berenson shoots her husband and never speaks another word, drawing psychotherapist Theo Faber into a dark obsession to uncover her motive.',
    ),
    BookModel(
      id: '9',
      title: 'Murder on the Orient Express',
      author: 'Agatha Christie',
      category: 'Mystery',
      numberOfPages: 315,
      availableQuantity: 4,
      price: 2.75,
      coverUrl: 'https://covers.openlibrary.org/b/isbn/9780062073501-L.jpg',
      description: 'When a snowdrift halts a luxury train through the Balkans and a passenger is found murdered, detective Hercule Poirot must unmask the killer among a carriage of suspects.',
    ),
    BookModel(
      id: '10',
      title: 'Meditations',
      author: 'Marcus Aurelius',
      category: 'Non-Fiction',
      numberOfPages: 256,
      availableQuantity: 5,
      price: 2.50,
      coverUrl: 'https://covers.openlibrary.org/b/isbn/9780812968255-L.jpg',
      description: 'The private Stoic journals of Roman Emperor Marcus Aurelius, offering timeless reflections on discipline, composure, duty, and living with clarity.',
    ),
    BookModel(
      id: '11',
      title: 'Atomic Habits',
      author: 'James Clear',
      category: 'Non-Fiction',
      numberOfPages: 320,
      availableQuantity: 7,
      price: 4.00,
      coverUrl: 'https://covers.openlibrary.org/b/isbn/9780735211292-L.jpg',
      description: 'A practical, science-backed framework showing how tiny daily improvements compound into remarkable long-term personal and professional results.',
    ),
    BookModel(
      id: '12',
      title: 'Guns, Germs, and Steel',
      author: 'Jared Diamond',
      category: 'Non-Fiction',
      numberOfPages: 480,
      availableQuantity: 2,
      price: 4.25,
      coverUrl: 'https://covers.openlibrary.org/b/isbn/9780393317558-L.jpg',
      description: 'A Pulitzer Prize-winning account of how geography, agriculture, and technology shaped the rise of civilizations across the last 13,000 years.',
    ),
    BookModel(
      id: '13',
      title: 'Clean Code',
      author: 'Robert C. Martin',
      category: 'Tech',
      numberOfPages: 464,
      availableQuantity: 3,
      price: 5.00,
      coverUrl: 'https://covers.openlibrary.org/b/isbn/9780132350884-L.jpg',
      description: 'A classic handbook of agile software craftsmanship covering readable naming, small functions, refactoring, and writing maintainable production code.',
    ),
    BookModel(
      id: '14',
      title: 'The Pragmatic Programmer',
      author: 'Andrew Hunt & David Thomas',
      category: 'Tech',
      numberOfPages: 352,
      availableQuantity: 2,
      price: 4.75,
      coverUrl: 'https://covers.openlibrary.org/b/isbn/9780201616224-L.jpg',
      description: 'Timeless software engineering guidance on orthogonality, debugging, automation, and building adaptable systems that stand the test of time.',
    ),
  ];
}
