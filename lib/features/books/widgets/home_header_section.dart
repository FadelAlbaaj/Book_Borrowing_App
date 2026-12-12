import 'package:book_borrowing_app/core/widgets/lumen_widgets.dart';
import 'package:book_borrowing_app/features/books/providers/books_provider.dart';
import 'package:book_borrowing_app/features/books/widgets/lumen_reading_note_strip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';



String _formatCategory(String cat) {
  if (cat.isEmpty) return cat;
  return '${cat[0].toUpperCase()}${cat.substring(1)}';
}

class HomeHeaderSection extends ConsumerWidget {
  final VoidCallback onAvatarTap;
  final VoidCallback onNotificationsTap;
  final VoidCallback onSearchTap;

  const HomeHeaderSection({
    super.key,
    required this.onAvatarTap,
    required this.onNotificationsTap,
    required this.onSearchTap,
  });

  String _timeAwareGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Fresh pages for your morning';
    if (hour < 17) return 'Afternoon reading with Lumen';
    return 'Lumen saved you a quiet spot';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final selectedCategory = ref.watch(
      booksProvider.select((s) => s.selectedCategory),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Greeting Header,Notifications
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  GestureDetector(
                    onTap: onAvatarTap,
                    child: LumenAvatarBadge(size: 42, cs: cs),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _timeAwareGreeting(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                        Text('Lumen', style: theme.textTheme.headlineMedium),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onNotificationsTap,
              style: IconButton.styleFrom(
                backgroundColor: cs.surface,
                side: BorderSide(color: cs.outlineVariant),
              ),
              icon: const Icon(Icons.notifications_none_rounded),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // 2. Search Trigger Bar
        GestureDetector(
          onTap: onSearchTap,
          child: Container(
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: cs.outlineVariant, width: 1.5),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.search_rounded,
                  size: 18,
                  color: cs.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Search by book title, author, or category...',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // 3. Category Filter Chips
        _HomeCategoriesBar(selectedCategory: selectedCategory),
        const SizedBox(height: 12),

        // 4. Daily Editorial Reading Note
        const Padding(
          padding: EdgeInsets.only(bottom: 10),
          child: LumenReadingNoteStrip(),
        ),

        // 5. Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              selectedCategory == 'All'
                  ? 'Available Books'
                  : _formatCategory(selectedCategory),
              style: theme.textTheme.titleMedium,
            ),
            TextButton(onPressed: onSearchTap, child: const Text('See All')),
          ],
        ),
      ],
    );
  }
}

class _HomeCategoriesBar extends ConsumerWidget {
  final String selectedCategory;

  const _HomeCategoriesBar({required this.selectedCategory});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final categoriesAsync = ref.watch(categoriesProvider);

    return SizedBox(
      height: 42,
      child: categoriesAsync.when(
        data: (categories) => ListView.separated(
          scrollDirection: Axis.horizontal,
          separatorBuilder: (_, _) => const SizedBox(width: 7),
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final cat = categories[index];
            final isSelected = cat == selectedCategory;
            return FilterChip(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
              selected: isSelected,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              label: Text(
                _formatCategory(cat),
                style: TextStyle(
                  color: isSelected ? cs.onPrimary : cs.onSurfaceVariant,
                ),
              ),
              onSelected: (_) =>
                  ref.read(booksProvider.notifier).loadInitial(category: cat),
            );
          },
        ),
        loading: () => ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          separatorBuilder: (_, _) => const SizedBox(width: 7),
          itemCount: 5,
          itemBuilder: (_, index) => Center(
            child: Container(
              width: index == 0 ? 52 : 76,
              height: 32,
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
        ),
        error: (error, _) {
          //debugPrint('categoriesProvider error: $error');
          return Align(
            alignment: AlignmentDirectional.center,
            child: ActionChip(
              backgroundColor: cs.error,
              avatar: Icon(Icons.refresh_rounded, size: 16, color: cs.onError),
              label: Text(
                'Couldn’t load categories • Retry',
                style: Theme.of(context).textTheme.bodySmall!
                    .copyWith(color: cs.onError),
              ),
              onPressed: () => ref.invalidate(categoriesProvider),
            ),
          );
        },
      ),
    );
  }
}
