import 'package:book_borrowing_app/core/navigation/navigation_provider.dart';
import 'package:book_borrowing_app/core/widgets/lumen_widgets.dart';
import 'package:book_borrowing_app/features/bag/providers/borrow_bag_provider.dart';
import 'package:book_borrowing_app/features/books/models/book_model.dart';
import 'package:book_borrowing_app/features/books/providers/books_provider.dart';
import 'package:book_borrowing_app/features/books/widgets/book_detail_header.dart';
import 'package:book_borrowing_app/features/books/widgets/state_box.dart';
import 'package:book_borrowing_app/features/favorites/providers/favorites_provider.dart';
import 'package:book_borrowing_app/features/orders/providers/orders_provider.dart';

import 'package:flutter/material.dart';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BookDetailsScreen extends ConsumerWidget {
  final BookModel book;

  const BookDetailsScreen({super.key, required this.book});

  void _handleAddToBag(
    BuildContext context,
    WidgetRef ref,
    BookModel displayBook,
  ) {
    ref.read(borrowBagProvider.notifier).addItem(displayBook);

    showLumenSnackBar(
      context,
      message: 'Added "${displayBook.title}" to your borrow bag',
      icon: Icons.shopping_bag_outlined,
      actionLabel: 'View Bag',
      onAction: () {
        ref.read(bottomNavIndexProvider.notifier).setIndex(0);
        Navigator.of(context).popUntil((route) => route.isFirst);
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final detailsAsync = ref.watch(bookDetailsProvider(book.id));
    final displayBook = switch (detailsAsync) {
      AsyncData(:final value) => value,
      _ => book,
    };

    final coverBook =
        (displayBook.coverUrl != null && displayBook.coverUrl!.isNotEmpty)
        ? displayBook
        : book;
    //TODO: replace with actual favorites provider
    final isFavorite = ref.watch(
      localFavoritesProvider.select((favs) => favs.containsKey(book.id)),
    );

    final isInBag = ref.watch(
      borrowBagProvider.select(
        (items) => items.any((i) => i.book.id == displayBook.id),
      ),
    );
    final isActivelyBorrowed = ref.watch(
      ordersProvider.select(
        (orders) => orders.any(
          (o) =>
              !o.isArchived && o.books.any((b) => b.bookId == displayBook.id),
        ),
      ),
    );
    final inStock = displayBook.availableQuantity > 0;
    final pagesValue = (displayBook.numberOfPages ?? 0) > 0
        ? '${displayBook.numberOfPages}'
        : (detailsAsync.isLoading ? '...' : '—');

    final String buttonLabel = isActivelyBorrowed
        ? 'Currently Borrowed — View Orders'
        : isInBag
        ? 'In Borrow Bag — View'
        : inStock
        ? 'Add to Borrow Bag'
        : 'Out of Stock';

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: BookDetailsHeader(
                book: displayBook,
                coverBook: coverBook,
                genreLabel: formatGenre(displayBook.category),
                onBack: () => Navigator.of(context).pop(),
              ),
            ),

            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Row(
                    children: [
                      Expanded(
                        child: StatBox(
                          value: '\$${displayBook.price.toStringAsFixed(2)}',
                          label: 'Price',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: StatBox(
                          value: '${displayBook.availableQuantity}',
                          label: inStock ? 'Left' : 'Out of stock',
                          valueColor: inStock ? cs.primary : cs.error,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: StatBox(value: pagesValue, label: 'Pages'),
                      ),
                    ],
                  ),

                  if (detailsAsync.hasError) ...[
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () => ref.invalidate(bookDetailsProvider(book.id)),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: cs.error.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: cs.error.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.refresh_rounded,
                              size: 18,
                              color: cs.error,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Could not refresh full details. Tap to retry.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: cs.error,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  // Synopsis Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cs.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: cs.outlineVariant),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Synopsis', style: theme.textTheme.titleMedium),
                        const SizedBox(height: 8),
                        Text(
                          displayBook.description.trim().isNotEmpty
                              ? displayBook.description.trim()
                              : 'No synopsis has been added for this edition yet.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: cs.onSurfaceVariant,
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),

        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: cs.surface,
            border: Border(top: BorderSide(color: cs.outlineVariant)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
              child: Row(
                children: [
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: Material(
                      color: cs.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: cs.outlineVariant),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        //TODO:replace with actual facorites provider
                        onTap: () => ref
                            .read(localFavoritesProvider.notifier)
                            .toggle(displayBook),
                        child: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          size: 21,
                          color: isFavorite ? cs.primary : cs.onSurface,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: isActivelyBorrowed
                          ? () {
                              ref
                                  .read(bottomNavIndexProvider.notifier)
                                  .setIndex(1);
                              Navigator.of(context)
                                  .popUntil((route) => route.isFirst);
                            }
                          : isInBag
                          ? () {
                              ref
                                  .read(bottomNavIndexProvider.notifier)
                                  .setIndex(0);
                              Navigator.of(context)
                                  .popUntil((route) => route.isFirst);
                            }
                          : inStock
                          ? () => _handleAddToBag(context, ref, displayBook)
                          : null,
                      child: Text(buttonLabel),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
