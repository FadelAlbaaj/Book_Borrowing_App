import 'package:book_borrowing_app/features/orders/models/borrow_order.dart';
import 'package:material_ui/material_ui.dart';

class OrderCard extends StatelessWidget {
  final BorrowOrder order;

  const OrderCard({super.key, required this.order});

  static const List<OrderStage> _deliveryStages = [
    OrderStage.preparing,
    OrderStage.shipped,
    OrderStage.received,
  ];

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    // A closed order has completed all delivery stages.
    final effectiveStage = order.stage == OrderStage.closed
        ? OrderStage.received
        : order.stage;

    final currentIndex = _deliveryStages.indexOf(effectiveStage);
    final showProgress = currentIndex >= 0;

    late final Color statusBackground;
    late final Color statusForeground;

    switch (order.stage) {
      case OrderStage.preparing:
      case OrderStage.shipped:
        statusBackground = cs.primaryContainer;
        statusForeground = cs.onPrimaryContainer;
        break;

      case OrderStage.received:
      case OrderStage.closed:
        statusBackground = cs.tertiaryContainer;
        statusForeground = cs.onTertiaryContainer;
        break;

      case OrderStage.canceled:
        statusBackground = cs.errorContainer;
        statusForeground = cs.onErrorContainer;
        break;

      case OrderStage.unknown:
        statusBackground = cs.surfaceContainerHighest;
        statusForeground = cs.onSurfaceVariant;
        break;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order ID and current status.
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  order.id,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: statusBackground,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    order.stage.label,
                    style: textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: statusForeground,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Payment type and total.
            Text(
              '${order.paymentMethod} • '
              '\$${order.totalFee.toStringAsFixed(2)}',
              style: textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 14),

            // Books included in the order.
            ...order.books.map(
              (book) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Icon(Icons.menu_book_outlined, size: 16, color: cs.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${book.title}'
                        '${book.copies > 1 ? ' × ${book.copies}' : ''}',
                        style: textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            if (order.books.isEmpty)
              Text(
                'Book details are not available.',
                style: textTheme.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),

            const SizedBox(height: 12),

            // One return date for the entire order.
            Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 16,
                  color: cs.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  'Return by: ${_formatDate(order.dueDate)}',
                  style: textTheme.bodySmall,
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Delivery location.
            Row(
              children: [
                Icon(Icons.location_on_outlined, size: 16, color: cs.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    order.location.isEmpty
                        ? 'No delivery location provided'
                        : order.location,
                    style: textTheme.bodySmall,
                  ),
                ),
              ],
            ),

            if (order.penalty > 0) ...[
              const SizedBox(height: 8),
              Text(
                'Penalty: \$${order.penalty.toStringAsFixed(2)}',
                style: textTheme.bodySmall?.copyWith(
                  color: cs.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],

            const SizedBox(height: 16),

            // Delivery progress: Preparing -> Shipped -> Received.
            if (showProgress)
              Row(
                children: List.generate(_deliveryStages.length, (index) {
                  final stage = _deliveryStages[index];
                  final isReached = index <= currentIndex;
                  final isCurrent = index == currentIndex;

                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: index < _deliveryStages.length - 1 ? 8 : 0,
                      ),
                      child: Column(
                        children: [
                          Container(
                            height: 4,
                            decoration: BoxDecoration(
                              color: isReached
                                  ? cs.primary
                                  : cs.secondary.withValues(alpha: 0.4),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            stage.label,
                            textAlign: TextAlign.center,
                            style: textTheme.bodySmall?.copyWith(
                              fontWeight: isCurrent
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              color: isReached
                                  ? cs.onSurface
                                  : cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),

            if (order.stage == OrderStage.closed) ...[
              const SizedBox(height: 10),
              Text(
                'All books have been returned.',
                style: textTheme.bodySmall?.copyWith(
                  color: cs.tertiary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],

            if (order.stage == OrderStage.canceled) ...[
              const SizedBox(height: 10),
              Text(
                'This order has been canceled.',
                style: textTheme.bodySmall?.copyWith(
                  color: cs.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],

            if (order.stage == OrderStage.unknown) ...[
              const SizedBox(height: 10),
              Text(
                'The server returned an unrecognized order status.',
                style: textTheme.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],

            const SizedBox(height: 14),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.lock_outline,
                    size: 16,
                    color: cs.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Order status is updated by the library owner only.',
                      style: textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
