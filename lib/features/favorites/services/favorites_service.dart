import 'package:book_borrowing_app/core/network/api_client.dart';
import 'package:book_borrowing_app/features/books/models/book_model.dart';
import 'package:book_borrowing_app/features/books/services/book_service.dart';

/// يتحدث مع السيرفر بخصوص المفضلة.
/// GET    /auth/favorites        -> { data: [ كتب ] }
/// POST   /auth/favorites/{id}   -> { data: { book_id, is_favorited } }
/// DELETE /auth/favorites/{id}
class FavoritesService {
  FavoritesService(this._api, {required this.useMock});

  final ApiClient _api;
  final bool useMock;

  Future<List<BookModel>> fetchFavorites() async {
    if (useMock) {
      await Future<void>.delayed(const Duration(milliseconds: 150));
      return BookService.mockBooks
          .where((b) => b.id == '2' || b.id == '5')
          .toList();
    }

    final res = await _api.get<Map<String, dynamic>>('/auth/favorites');
    final list = (res.data?['data'] as List<dynamic>?) ?? [];
    return list
        .map((e) => BookModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> addFavorite(String bookId) async {
    if (useMock) return;
    await _api.post<dynamic>('/auth/favorites/$bookId');
  }

  Future<void> removeFavorite(String bookId) async {
    if (useMock) return;
    await _api.delete<dynamic>('/auth/favorites/$bookId');
  }
}