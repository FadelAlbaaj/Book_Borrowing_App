import 'package:book_borrowing_app/core/navigation/lumen_page_route.dart';
import 'package:book_borrowing_app/core/widgets/lumen_widgets.dart';
import 'package:book_borrowing_app/features/books/providers/books_provider.dart';
import 'package:book_borrowing_app/features/books/screens/book_details_screen.dart';
import 'package:book_borrowing_app/features/books/widgets/book_card.dart';
import 'package:book_borrowing_app/features/books/widgets/categories_chip_bar.dart';
import 'package:book_borrowing_app/features/favorites/providers/favorites_provider.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SearchScreen extends ConsumerStatefulWidget {
  final bool autofocusSearch;

  const SearchScreen({super.key, this.autofocusSearch = true});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;

    if (currentScroll >= maxScroll - 200) {
      ref.read(searchBooksProvider.notifier).loadNextPage();
    }
  }

  void _clearQuery() {
    _searchController.clear();
    ref.read(searchBooksProvider.notifier).onQueryChanged('');
    ref.read(searchBooksProvider.notifier).submitNow();
  }

  void _resetAll() {
    _searchController.clear();
    ref.read(searchBooksProvider.notifier).resetFilters();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final searchState = ref.watch(searchBooksProvider);
    final count = searchState.total ?? searchState.books.length;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          controller: _scrollController,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Top Row: Title + Close button
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Search Library',
                          style: theme.textTheme.headlineMedium,
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: IconButton.styleFrom(
                            backgroundColor: cs.surface,
                            side: BorderSide(color: cs.outlineVariant),
                          ),
                          icon: const Icon(Icons.close_rounded, size: 20),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // 2. Search Input
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _searchController,
                      builder: (context, value, _) {
                        final hasText = value.text.isNotEmpty;

                        return TextField(
                          controller: _searchController,
                          autofocus: widget.autofocusSearch,
                          textInputAction: TextInputAction.search,
                          textAlignVertical: TextAlignVertical.center,
                          style: theme.textTheme.bodyMedium,
                          onChanged: (val) => ref
                              .read(searchBooksProvider.notifier)
                              .onQueryChanged(val),
                          onSubmitted: (_) => ref
                              .read(searchBooksProvider.notifier)
                              .submitNow(),
                          decoration: InputDecoration(
                            isDense: true,
                            filled: true,
                            fillColor: cs.surface,
                            hintText:
                                'Search by book title, author, or category...',
                            hintStyle: theme.textTheme.bodySmall,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            prefixIcon: Padding(
                              padding: const EdgeInsets.only(
                                left: 14,
                                right: 8,
                              ),
                              child: Icon(
                                Icons.search_rounded,
                                size: 19,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            prefixIconConstraints: const BoxConstraints(
                              minWidth: 0,
                              minHeight: 0,
                            ),
                            suffixIcon: hasText
                                ? IconButton(
                                    onPressed: _clearQuery,
                                    visualDensity: VisualDensity.compact,
                                    icon: Icon(
                                      Icons.cancel_rounded,
                                      size: 18,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  )
                                : null,
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(
                                color: cs.outlineVariant,
                                width: 1.2,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(
                                color: cs.primary,
                                width: 1.5,
                              ),
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 12),

                    // 3. Category Filter Chips
                    CategoryChipsBar(
                      selectedCategory: searchState.selectedCategory,
                      onCategorySelected: (cat) {
                        ref
                            .read(searchBooksProvider.notifier)
                            .selectCategory(cat);
                      },
                    ),
                    const SizedBox(height: 12),

                    // 4. Results Count, In Stock Filter
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          searchState.isLoading
                              ? 'Results'
                              : '$count ${count == 1 ? 'Result' : 'Results'}',
                          style: theme.textTheme.titleMedium,
                        ),
                        FilterChip(
                          selected: searchState.availableOnly,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 0,
                          ),
                          label: Text(
                            'In stock',
                            style: TextStyle(
                              color: searchState.availableOnly
                                  ? cs.onPrimary
                                  : cs.onSurfaceVariant,
                            ),
                          ),
                          onSelected: (_) => ref
                              .read(searchBooksProvider.notifier)
                              .toggleAvailableOnly(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Body States: Loading/ Error/ Empty/Results Grid
            if (searchState.isLoading)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: LumenLoadingView(
                  message: 'Lumen is searching the shelves...',
                ),
              )
            else if (searchState.error != null && searchState.books.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: LumenStatusView(
                  message: 'Lumen lost the catalog trail. Tap to retry.',
                  onTap: () =>
                      ref.read(searchBooksProvider.notifier).loadInitial(),
                ),
              )
            else if (searchState.books.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const LumenStatusView(message: 'No matching books found.'),
                    if (searchState.hasActiveFilters) ...[
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: _resetAll,
                        child: const Text('Reset filters'),
                      ),
                    ],
                  ],
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final book = searchState.books[index];

                    return Consumer(
                      builder: (context, ref, _) {
                        //TODO:replace with actual favorites provider
                        final isFav = ref.watch(
                          localFavoritesProvider.select(
                            (favs) => favs.containsKey(book.id),
                          ),
                        );

                        return BookCard(
                          book: book,
                          isFavorite: isFav,
                          onTap: () {
                            Navigator.of(context).push(
                              lumenPageRoute(BookDetailsScreen(book: book)),
                            );
                          },
                          onFavoriteTap: () {
                            //TODO:replace with actual favorites provider
                            ref
                                .read(localFavoritesProvider.notifier)
                                .toggle(book);
                          },
                        );
                      },
                    );
                  }, childCount: searchState.books.length),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.56,
                  ),
                ),
              ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 18, 0, 28),
                child: searchState.isLoadingMore
                    ? Text(
                        textAlign: TextAlign.center,
                        'Lumen is fetching more books...',
                        style: theme.textTheme.bodySmall,
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
