import 'package:flutter/material.dart';
import 'package:book_borrowing_app/core/constants/app_colors.dart';
import 'package:book_borrowing_app/features/orders/models/borrow_order.dart';

class OrderCard extends StatelessWidget {
  final BorrowOrder order;

  const OrderCard({super.key, required this.order});

  String _formatDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  final year = date.year.toString();
  return '$year-$month-$day';
}
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final currentIndex = OrderStage.values.indexOf(order.stage);
    final activeColor = AppColors.primary;
    final inactiveColor = AppColors.secondary.withValues(alpha: 0.4);
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                    color: AppColors.successDark,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    '${order.isPaid ? 'Paid' : 'Unpaid'} • \$${order.totalFee.toStringAsFixed(2)}',
                    style: textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
...order.books.map(
  (book) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            '• ${book.title}',
            style: textTheme.bodyMedium,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          'Return date: ${_formatDate(book.returnDate)}',
          style: textTheme.bodySmall,
        ),
      ],
    ),
  ),
),
        SizedBox(height: 6,),

            Row(
  children: [
    Icon(
      Icons.location_on_outlined,
      size: 16,
      color: AppColors.primary,
    ),
    const SizedBox(width: 4),
    Expanded(
      child: Text(
        '${order.location} • ${order.paymentMethod}',
        style: textTheme.bodySmall,
      ),
    ),
  ],
)    ,
              const SizedBox(height: 14),
        Row(
            children: List.generate(OrderStage.values.length, (i) {
        final stage = OrderStage.values[i];
    final isReached = i <= currentIndex;
    final isCurrent = i == currentIndex;

    return Expanded(
      child: Padding(
        padding: EdgeInsets.only(
          right: i < OrderStage.values.length - 1 ? 8 : 0,
        ),
        child: Column(
          children: [
            Container(
              height: 4,
              decoration: BoxDecoration(
                color: isReached ? activeColor : inactiveColor,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              stage.label,
              style: textTheme.bodySmall?.copyWith(
                fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
                color: isReached
                    ? textTheme.bodyMedium?.color
                    : textTheme.bodySmall?.color?.withValues(alpha: 0.65),
              ),
            ),
          ],
        ),
      ),
    );
  }),
),
const SizedBox(height: 14),
Container(
  width: double.infinity,
  padding: const EdgeInsets.all(12),
  decoration: BoxDecoration(
    color: AppColors.surfaceAltLight,
    borderRadius: BorderRadius.circular(12),
  ),
  child: Row(
    children: [
      const Icon(Icons.lock_outline, size: 16),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          'Order status & payment are updated by the library owner only',
          style: textTheme.bodySmall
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