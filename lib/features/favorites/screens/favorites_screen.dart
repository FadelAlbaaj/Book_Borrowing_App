import 'package:book_borrowing_app/core/navigation/lumen_page_route.dart';
import 'package:book_borrowing_app/core/widgets/lumen_floating_dock.dart';
import 'package:book_borrowing_app/core/widgets/lumen_widgets.dart';
import 'package:book_borrowing_app/features/books/models/book_model.dart';
import 'package:book_borrowing_app/features/books/providers/books_provider.dart';
import 'package:book_borrowing_app/features/books/screens/book_details_screen.dart';
import 'package:book_borrowing_app/features/books/widgets/book_card.dart';
import 'package:book_borrowing_app/features/favorites/providers/favorites_provider.dart';
import 'package:book_borrowing_app/features/books/widgets/categories_chip_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FavoritesScreen extends ConsumerStatefulWidget {
  const FavoritesScreen({super.key});

  @override
  ConsumerState<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends ConsumerState<FavoritesScreen> {
  String _selectedCategory = 'All';

  void _openBookDetails(BookModel book) {
    Navigator.of(context).push(lumenPageRoute(BookDetailsScreen(book: book)));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final bottomSpace =
        MediaQuery.paddingOf(context).bottom + LumenFloatingDock.dockHeight;

    // providers Fadel
    final booksState = ref.watch(booksProvider);

    final favoriteBooks = ref.watch(localFavoritesProvider).values.toList();

    final filteredBooks = _selectedCategory == 'All'
        ? favoriteBooks
        : favoriteBooks
              .where((book) => book.category == _selectedCategory)
              .toList();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Favorites', style: textTheme.titleLarge),
                Text('Your saving reading shelf', style: textTheme.bodySmall),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: cs.secondaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${favoriteBooks.length}',
                style: textTheme.labelMedium?.copyWith(
                  color: cs.onSecondaryContainer,
                ),
              ),
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CategoryChipsBar(
              selectedCategory: _selectedCategory,
              onCategorySelected: (cat) =>
                  setState(() => _selectedCategory = cat),
            ),

            const SizedBox(height: 12),
            Expanded(
              child: booksState.isLoading
                  ? const LumenLoadingView(message: '')
                  : filteredBooks.isEmpty
                  ? LumenStatusView(
                      message: _selectedCategory == 'All'
                          ? 'Lumen checked the shelves—no saved books yet'
                          : 'Lumen checked the shelves—no saved in this category yet.',
                    )
                  : GridView.builder(
                      padding: EdgeInsets.only(bottom: bottomSpace),
                      itemCount: filteredBooks.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.56,
                          ),
                      itemBuilder: (context, index) {
                        final book = filteredBooks[index];
                        return BookCard(
                          book: book,
                          isFavorite: true,
                          onTap: () => _openBookDetails(book),
                          onFavoriteTap: () => ref
                              .read(localFavoritesProvider.notifier)
                              .toggle(book),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
