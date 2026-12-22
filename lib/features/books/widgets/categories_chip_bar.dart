import 'package:book_borrowing_app/features/books/models/book_model.dart';
import 'package:book_borrowing_app/features/books/providers/books_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CategoryChipsBar extends ConsumerWidget {
  final String selectedCategory;
  final ValueChanged<String> onCategorySelected;

  const CategoryChipsBar({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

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
                formatGenre(cat),
                style: TextStyle(
                  color: isSelected ? cs.onPrimary : cs.onSurfaceVariant,
                ),
              ),
              onSelected: (_) => onCategorySelected(cat),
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
        error: (_, _) => Align(
          alignment: AlignmentDirectional.center,
          child: ActionChip(
            backgroundColor: cs.error,
            avatar: Icon(Icons.refresh_rounded, size: 16, color: cs.onError),
            label: Text(
              'Could not load categories - Retry',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: cs.onError),
            ),
            onPressed: () => ref.invalidate(categoriesProvider),
          ),
        ),
      ),
    );
  }
}
