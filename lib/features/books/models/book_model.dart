class BookModel {
  final String id;
  final String title;
  final String author;
  final String category;
  final int availableQuantity;
  final int? numberOfPages;
  final double price;
  final String description;
  final String? coverUrl;

  const BookModel({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.availableQuantity,
    required this.price,
    required this.description,
    this.coverUrl,
    this.numberOfPages,
  });

  factory BookModel.fromJson(Map<String, dynamic> json) {
    return BookModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      author: json['author']?.toString() ?? '',
      category: json['genre']?.toString() ?? '',
      availableQuantity: int.tryParse('${json['number_of_copies'] ?? 0}') ?? 0,
      numberOfPages: int.tryParse('${json['number_of_pages'] ?? 0}') ?? 0,
      price: double.tryParse('${json['price'] ?? 0}') ?? 0.0,
      description: json['description']?.toString() ?? '',
      coverUrl: json['cover_photo']?.toString() ?? '',
    );
  }
}

String formatGenre(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return '';
  return '${trimmed[0].toUpperCase()}${trimmed.substring(1)}';
}

class PaginatedBooks {
  final List<BookModel> books;
  final int currentPage;
  final int lastPage;
  final int? total;
  const PaginatedBooks({
    required this.books,
    required this.currentPage,
    required this.lastPage,
    this.total,
  });

  bool get hasMore => currentPage < lastPage;

  factory PaginatedBooks.fromJson(
    Map<String, dynamic> json, {
    int fallbackPage = 1,
    int perPage = 40,
  }) {
    final list = (json['data'] as List<dynamic>? ?? [])
        .map((e) => BookModel.fromJson(e as Map<String, dynamic>))
        .toList();
    final total = int.tryParse('${json['total'] ?? ''}') ?? list.length;
    final lastPage = (total / perPage).ceil().clamp(1, 999999);

    return PaginatedBooks(
      books: list,
      currentPage: fallbackPage,
      lastPage: lastPage,
      total: total,
    );
  }
}
