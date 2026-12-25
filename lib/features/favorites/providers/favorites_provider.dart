import 'package:book_borrowing_app/core/network/api_client.dart';
import 'package:book_borrowing_app/features/auth/providers/auth_provider.dart';
import 'package:book_borrowing_app/features/books/models/book_model.dart';
import 'package:book_borrowing_app/features/favorites/services/favorites_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final favoritesServiceProvider = Provider<FavoritesService>((ref) {
  final useMock = (dotenv.env['USE_MOCK'] ?? 'true') == 'true';
  return FavoritesService(ref.read(apiClientProvider), useMock: useMock);
});

class LocalFavoritesNotifier extends Notifier<Map<String, BookModel>> {
  @override
  Map<String, BookModel> build() {
    // إذا تغيّرت حالة الدخول (دخول/خروج) يُعاد بناء المفضلة وتُحمَّل من جديد
    final loggedIn = ref.watch(authProvider.select((s) => s.isLoggedIn));
    if (loggedIn) Future.microtask(load);
    return {};
  }

  /// يجلب مفضلة المستخدم من السيرفر
  Future<void> load() async {
    try {
      final books = await ref.read(favoritesServiceProvider).fetchFavorites();
      state = {for (final b in books) b.id: b};
    } catch (_) {
      // لا اتصال: نُبقي ما هو معروض
    }
  }

  /// يضيف الكتاب أو يحذفه من المفضلة
  Future<void> toggle(BookModel book) async {
    final service = ref.read(favoritesServiceProvider);
    final wasFavorite = state.containsKey(book.id);

    // 1) غيّر الشاشة فوراً
    final next = {...state};
    wasFavorite ? next.remove(book.id) : next[book.id] = book;
    state = next;

    // 2) أخبر السيرفر، وإن فشل تراجع عن التغيير
    try {
      if (wasFavorite) {
        await service.removeFavorite(book.id);
      } else {
        await service.addFavorite(book.id);
      }
    } catch (_) {
      final undo = {...state};
      wasFavorite ? undo[book.id] = book : undo.remove(book.id);
      state = undo;
    }
  }
}

final localFavoritesProvider =
    NotifierProvider<LocalFavoritesNotifier, Map<String, BookModel>>(
      LocalFavoritesNotifier.new,
    );