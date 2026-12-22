import 'dart:math';

import 'package:book_borrowing_app/core/widgets/lumen_widgets.dart';
import 'package:book_borrowing_app/features/books/models/book_model.dart';
import 'package:book_borrowing_app/features/books/widgets/book_cover_view.dart';
import 'package:material_ui/material_ui.dart';

void showLumenSurpriseSheet({
  required BuildContext context,
  required List<BookModel> books,
  ValueChanged<BookModel>? onInspect,
}) {
  if (books.isEmpty) return;

  final random = Random();
  var currentPick = books[random.nextInt(books.length)];

  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      final theme = Theme.of(sheetContext);
      final cs = theme.colorScheme;

      return StatefulBuilder(
        builder: (context, setModalState) {
          void pickAnother() {
            if (books.length <= 1) return;
            BookModel next;
            do {
              next = books[random.nextInt(books.length)];
            } while (next.id == currentPick.id);
            setModalState(() => currentPick = next);
          }

          return Container(
            margin: const EdgeInsets.fromLTRB(12, 0, 12, 16),
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: cs.outlineVariant),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: cs.outlineVariant,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    LumenAvatarBadge(size: 32, cs: cs),
                    const SizedBox(width: 10),
                    Text('Lumen recommends', style: theme.textTheme.titleSmall),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: cs.outlineVariant),
                  ),
                  child: Row(
                    children: [
                      BookCoverView(
                        book: currentPick,
                        width: 54,
                        height: 76,
                        borderRadius: 5,
                        compact: true,
                        showShadow: true,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              currentPick.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              currentPick.author,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall,
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Text(
                                  '\$${currentPick.price.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: cs.primary,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: cs.secondaryContainer,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    '${currentPick.availableQuantity} left',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: cs.onSecondaryContainer,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: books.length > 1 ? pickAnother : null,
                        icon: const Icon(Icons.shuffle_rounded, size: 18),
                        label: Text(
                          'Another pick',
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        onPressed: () {
                          Navigator.pop(sheetContext);
                          onInspect?.call(currentPick);
                        },
                        child: const Text('Inspect'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      );
    },
  );
}
