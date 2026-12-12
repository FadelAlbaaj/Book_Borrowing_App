import 'package:flutter/material.dart';
import 'package:book_borrowing_app/core/constants/app_colors.dart';
import 'book_card.dart';
import 'package:book_borrowing_app/features/books/models/book.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:book_borrowing_app/features/favorites/providers/favorites_provider.dart';
class FavoritesScreen extends ConsumerStatefulWidget {
  const FavoritesScreen({super.key});

  @override
 ConsumerState<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends ConsumerState<FavoritesScreen> {
  final List<Book> _allBooks = [
  Book(
    id: 1,
    title: 'Lanterns of the Old Quarter',
    author: 'rida',
    category: 'Literature',
    price: 3.7,
    stockLeft: 8,
    colorCover: AppColors.primary,
  ),
  Book(
    id: 2,
    title: 'Notes on Quietude',
    author: 'ali',
    category: 'Tech',
    price: 3.7,
    stockLeft: 8,
    colorCover: AppColors.primary,
  ),
  Book(
    id: 3,
    title: 'Crafted Systems',
    author: 'ahmad',
    category: 'Philosophy',
    price: 3.7,
    stockLeft: 8,
    colorCover: AppColors.primary,
  ),
  Book(
    id: 4,
    title: 'Orbit of Glass',
    author: 'abood',
    category: 'Sci-Fi',
    price: 3.7,
    stockLeft: 8,
    colorCover: AppColors.primary,
  ),
];
 /* void _removeBookAt(int index) {
    setState(() {
      _favorites.removeAt(index);
    });
  }*/
final List<String> _categories = [
  'All',
  'Literature',
  'Sci-Fi',
  'Tech',
  'Philosophy',
];

String _selectedCategory = 'All';
void _openBookDetails(Book book) {
  // TODO: Navigator.push أرسل  book
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('Opening details for: ${book.title ?? ''}'),
    ),
  );
}
  @override
  Widget build(BuildContext context) {
    final favoriteIds = ref.watch(localFavoritesProvider);
final favoriteBooks = _allBooks
    .where((book) => favoriteIds.contains(book.id.toString()))
    .toList();

final filteredBooks = _selectedCategory == 'All'
    ? favoriteBooks
    : favoriteBooks
        .where((book) => book.category == _selectedCategory)
        .toList();
    final textTheme = Theme.of(context).textTheme;
    
  
    return Scaffold(
      appBar:  AppBar(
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
          color: AppColors.secondary,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          '${favoriteBooks.length}',
          style: textTheme.labelMedium,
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
          children: _categories.map((category) {
            final isSelected = category == _selectedCategory;

            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedCategory = category;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.muted,
                    ),
                  ),
                  child: Text(
                    category,
                    style: textTheme.bodySmall?.copyWith(
                      color: isSelected
                          ? AppColors.surfaceLight
                          : textTheme.bodySmall?.color,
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
  child: filteredBooks.isEmpty
      ? Center(
          child: Text(
            _selectedCategory == 'All'
                ? 'No saved books yet'
                : 'No books in this category',
          ),
        )
      : GridView.builder(
          itemCount: filteredBooks.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.72,
          ),
          itemBuilder: (context, index) {
           final book = filteredBooks[index];
  return BookCard(
    book: book,
    onTap: () => _openBookDetails(book),
   onRemove: () {
  ref.read(localFavoritesProvider.notifier).toggle(book.id.toString());
},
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