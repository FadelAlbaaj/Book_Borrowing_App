import 'package:book_borrowing_app/core/widgets/lumen_widgets.dart';
import 'package:book_borrowing_app/features/books/models/book_model.dart';
import 'package:book_borrowing_app/features/books/providers/books_provider.dart';
import 'package:book_borrowing_app/features/books/widgets/book_card.dart';
import 'package:book_borrowing_app/features/favorites/providers/favorites_provider.dart';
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
    // TODO: Navigator.push إلى صفحة تفاصيل الكتاب
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Opening details for: ${book.title}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    // providers Fadel
    final booksState = ref.watch(booksProvider);
    final categories = ref
        .watch(categoriesProvider)
        .maybeWhen(data: (list) => list, orElse: () => const ['All']);

    // ids 
    final favoriteIds = ref.watch(localFavoritesProvider);

    final favoriteBooks = booksState.books
        .where((book) => favoriteIds.contains(book.id))
        .toList();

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
                Text('Your saving reading shelf', style: textTheme.titleSmall),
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
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: categories.map((category) {
                  final isSelected = category == _selectedCategory;

                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedCategory = category),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected ? cs.primary : cs.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected ? cs.primary : cs.outlineVariant,
                          ),
                        ),
                        child: Text(
                          category,
                          style: textTheme.bodySmall?.copyWith(
                            color: isSelected ? cs.onPrimary : cs.onSurface,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: booksState.isLoading
                  ? const LumenLoadingView()
                  : filteredBooks.isEmpty
                  ? Center(
                      child: Text(
                        _selectedCategory == 'All'
                            ? 'No saved books yet'
                            : 'No books in this category',
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.only(bottom: 120),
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
                              .toggle(book.id),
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