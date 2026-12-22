import 'package:book_borrowing_app/core/widgets/lumen_widgets.dart';
import 'package:book_borrowing_app/features/books/providers/books_provider.dart';
import 'package:book_borrowing_app/features/books/widgets/categories_chip_bar.dart';
import 'package:book_borrowing_app/features/books/widgets/lumen_reading_note_strip.dart';
import 'package:material_ui/material_ui.dart';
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
        CategoryChipsBar(
          selectedCategory: selectedCategory,
          onCategorySelected: (cat) =>
              ref.read(booksProvider.notifier).loadInitial(category: cat),
        ),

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
