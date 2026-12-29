import 'package:book_borrowing_app/core/navigation/lumen_page_route.dart';
import 'package:book_borrowing_app/core/widgets/lumen_floating_dock.dart';
import 'package:book_borrowing_app/core/widgets/lumen_widgets.dart';
import 'package:book_borrowing_app/features/books/models/book_model.dart';
import 'package:book_borrowing_app/features/books/screens/book_details_screen.dart';
import 'package:book_borrowing_app/features/books/widgets/book_card.dart';
import 'package:book_borrowing_app/features/books/widgets/categories_chip_bar.dart';
import 'package:book_borrowing_app/features/favorites/providers/favorites_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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

  void _removeFavorite(BookModel book, double bottomSpace) {
    final notifier = ref.read(localFavoritesProvider.notifier);

    notifier.toggle(book);

    showLumenSnackBar(
      icon: Icons.favorite_border,
      onAction: () => notifier.toggle(book),
      context,
      actionLabel: 'undo',
      message: 'Removed "${book.title}" from favorites',
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final bottomSpace =
        MediaQuery.paddingOf(context).bottom + LumenFloatingDock.dockHeight;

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
                Text('Your saved reading shelf', style: textTheme.bodySmall),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: cs.secondaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${filteredBooks.length}',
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
              child: filteredBooks.isEmpty
                  ? LumenStatusView(
                      message: _selectedCategory == 'All'
                          ? 'Lumen checked the shelves—no saved books yet'
                          : 'Lumen checked the shelves—no saved books in this category yet.',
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
                        return _RemovableFavoriteCard(
                          key: ValueKey(book.id),
                          book: book,
                          onTap: () => _openBookDetails(book),
                          onRemove: () => _removeFavorite(book, bottomSpace),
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

class _RemovableFavoriteCard extends StatefulWidget {
  final BookModel book;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _RemovableFavoriteCard({
    super.key,
    required this.book,
    required this.onTap,
    required this.onRemove,
  });

  @override
  State<_RemovableFavoriteCard> createState() => _RemovableFavoriteCardState();
}

class _RemovableFavoriteCardState extends State<_RemovableFavoriteCard> {
  bool _isRemoving = false;

  Future<void> _handleUnfavorite() async {
    if (_isRemoving) return;
    setState(() => _isRemoving = true);
    await Future.delayed(const Duration(milliseconds: 180));
    if (!mounted) return;
    widget.onRemove();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: _isRemoving ? 0.0 : 1.0,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      child: AnimatedScale(
        scale: _isRemoving ? 0.92 : 1.0,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        child: BookCard(
          book: widget.book,
          isFavorite: !_isRemoving,
          onTap: _isRemoving ? () {} : widget.onTap,
          onFavoriteTap: _handleUnfavorite,
        ),
      ),
    );
  }
}
