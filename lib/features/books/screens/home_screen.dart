import 'package:book_borrowing_app/core/navigation/lumen_page_route.dart';
import 'package:book_borrowing_app/core/widgets/lumen_widgets.dart';
import 'package:book_borrowing_app/features/books/providers/books_provider.dart';
import 'package:book_borrowing_app/features/books/screens/search_screen.dart';
import 'package:book_borrowing_app/features/books/widgets/book_card.dart';
import 'package:book_borrowing_app/features/books/widgets/home_header_section.dart';
import 'package:book_borrowing_app/features/books/widgets/surprise_pick_sheet.dart';
import 'package:book_borrowing_app/features/favorites/providers/favorites_provider.dart';
import 'package:book_borrowing_app/features/books/screens/book_details_screen.dart';

//import 'package:flutter/material.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<bool> _showScrollToTop = ValueNotifier(false);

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
      ref.read(booksProvider.notifier).loadNextPage();
    }

    final shouldShow = currentScroll > 350;
    if (shouldShow != _showScrollToTop.value) {
      _showScrollToTop.value = shouldShow;
    }
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _showScrollToTop.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final booksState = ref.watch(booksProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            RefreshIndicator(
              color: cs.primary,
              backgroundColor: cs.surface,
              onRefresh: () async {
                ref.invalidate(categoriesProvider);
                await ref.read(booksProvider.notifier).loadInitial();
              },
              child: CustomScrollView(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    sliver: SliverToBoxAdapter(
                      child: HomeHeaderSection(
                        onAvatarTap: () => showLumenSurpriseSheet(
                          context: context,
                          books: booksState.books,
                          onInspect: (book) {
                            Navigator.of(context).push(
                              lumenPageRoute(BookDetailsScreen(book: book)),
                            );
                          },
                        ),
                        onNotificationsTap: () {
                          // TODO: NotificationsScreen
                        },
                        onSearchTap: () {
                          Navigator.of(context)
                              .push(lumenPageRoute(const SearchScreen()));
                        },
                      ),
                    ),
                  ),

                  if (booksState.isLoading)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: LumenLoadingView(),
                    )
                  else if (booksState.error != null && booksState.books.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: LumenStatusView(
                        message: 'Lumen tripped over a cable. Tap to retry.',
                        onTap: () =>
                            ref.read(booksProvider.notifier).loadInitial(),
                      ),
                    )
                  else if (booksState.books.isEmpty)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: LumenStatusView(
                        message: 'Lumen checked the shelves—nothing in this category yet.',
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      sliver: SliverGrid(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final book = booksState.books[index];
                          return Consumer(
                            builder: (context, ref, _) {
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
                                    lumenPageRoute(
                                      BookDetailsScreen(book: book),
                                    ),
                                  );
                                },
                                onFavoriteTap: () {
                                  ref
                                      .read(localFavoritesProvider.notifier)
                                      .toggle(book);
                                },
                              );
                            },
                          );
                        }, childCount: booksState.books.length),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: 0.56,
                            ),
                      ),
                    ),

                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(0, 18, 0, 110),
                      child: booksState.isLoadingMore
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

            PositionedDirectional(
              end: 16,
              bottom: MediaQuery.paddingOf(context).bottom + 96,
              child: ValueListenableBuilder<bool>(
                valueListenable: _showScrollToTop,
                builder: (context, show, child) => IgnorePointer(
                  ignoring: !show,
                  child: AnimatedOpacity(
                    opacity: show ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 220),
                    child: AnimatedScale(
                      scale: show ? 1.0 : 0.85,
                      duration: const Duration(milliseconds: 220),
                      child: child,
                    ),
                  ),
                ),
                child: FloatingActionButton.small(
                  heroTag: 'home-scroll-top',
                  onPressed: _scrollToTop,
                  backgroundColor: cs.primary,
                  foregroundColor: cs.onPrimary,
                  child: const Icon(Icons.keyboard_arrow_up_rounded),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
