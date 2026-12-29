import 'package:book_borrowing_app/core/navigation/navigation_provider.dart';
import 'package:book_borrowing_app/core/widgets/lumen_widgets.dart';
import 'package:book_borrowing_app/features/bag/models/bag_item.dart';
import 'package:book_borrowing_app/features/bag/providers/borrow_bag_provider.dart';
import 'package:book_borrowing_app/features/orders/providers/orders_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BorrowBagScreen extends ConsumerStatefulWidget {
  const BorrowBagScreen({super.key});

  @override
  ConsumerState<BorrowBagScreen> createState() => _BorrowBagScreenState();
}

class _BorrowBagScreenState extends ConsumerState<BorrowBagScreen> {
  final TextEditingController _locationController = TextEditingController(
    text: 'Jaramana, Rif Dimashq - Building 12',
  );

  DateTime _selectedDueDate = DateTime.now().add(const Duration(days: 14));

  bool _isSubmitting = false;

  DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  Future<void> _pickDueDate() async {
    final today = _dateOnly(DateTime.now());
    final lastAllowedDate = today.add(const Duration(days: 30));

    var initialDate = _dateOnly(_selectedDueDate);

    if (initialDate.isBefore(today)) {
      initialDate = today;
    } else if (initialDate.isAfter(lastAllowedDate)) {
      initialDate = lastAllowedDate;
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: today,
      lastDate: lastAllowedDate,
    );

    if (picked != null && mounted) {
      setState(() {
        _selectedDueDate = _dateOnly(picked);
      });
    }
  }

  Future<void> _confirmBorrow(List<BagItem> bagItems, double totalFee) async {
    if (_isSubmitting || bagItems.isEmpty) return;

    final locationText = _locationController.text.trim();

    if (locationText.isEmpty) {
      showLumenSnackBar(
        context,
        message: 'Please enter a delivery or pickup address.',
        isError: true,
      );
      return;
    }

    final today = _dateOnly(DateTime.now());
    final latestDate = today.add(const Duration(days: 30));
    final dueDate = _dateOnly(_selectedDueDate);

    if (dueDate.isBefore(today) || dueDate.isAfter(latestDate)) {
      showLumenSnackBar(
        context,
        message: 'Return date must be within 30 days.',
        isError: true,
      );
      return;
    }

    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        actionsAlignment: MainAxisAlignment.center,
        actionsOverflowAlignment: OverflowBarAlignment.center,
        backgroundColor: cs.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: cs.outlineVariant),
        ),
        title: Text('Confirm Borrow?', style: textTheme.titleLarge),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'You are about to borrow ${bagItems.length} '
              '${bagItems.length == 1 ? 'book' : 'books'} '
              'for \$${totalFee.toStringAsFixed(2)}.',
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            Text('Location: $locationText', style: textTheme.bodySmall),
            const SizedBox(height: 4),
            Text(
              'Return date: ${_formatDate(dueDate)}',
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: 4),
            Text('Payment: Cash', style: textTheme.bodySmall),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isSubmitting = true);

    try {
      final createdOrder = await ref
          .read(ordersProvider.notifier)
          .createOrder(
            items: bagItems,
            location: locationText,
            dueDate: dueDate,
          );

      if (!mounted) return;

      // Clear the bag only after the backend confirms success.
      ref.read(borrowBagProvider.notifier).clear();

      showLumenSnackBar(
        context,
        message: 'Order ${createdOrder.id} confirmed - Cash',
        icon: Icons.check_circle_outline_rounded,
      );

      // Navigate to the Orders tab.
      ref.read(bottomNavIndexProvider.notifier).setIndex(1);
    } catch (error) {
      if (!mounted) return;

      showLumenSnackBar(context, message: error.toString(), isError: true);
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  void dispose() {
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final bagItems = ref.watch(borrowBagProvider);
    final isEmpty = bagItems.isEmpty;

    final totalFee = bagItems.fold<double>(
      0.0,
      (sum, item) => sum + item.book.price,
    );

    final bottomSpace = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Borrow Bag', style: textTheme.titleLarge),
                Text(
                  'Review return date, location & payment',
                  style: textTheme.bodySmall,
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: cs.secondaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${bagItems.length} ${bagItems.length == 1 ? 'book' : 'books'}',
                style: textTheme.labelMedium?.copyWith(
                  color: cs.onSecondaryContainer,
                ),
              ),
            ),
          ],
        ),
      ),
      body: isEmpty
          ? Center(
              child: Padding(
                padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + bottomSpace),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.auto_stories_rounded,
                      size: 56,
                      color: cs.primary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Your borrow bag is empty',
                      textAlign: TextAlign.center,
                      style: textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Explore the shelves and add books you would like to borrow.',
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: () {
                        ref.read(bottomNavIndexProvider.notifier).setIndex(2);
                      },
                      child: const Text('Browse Books'),
                    ),
                  ],
                ),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.all(16),
                    itemCount: bagItems.length + 1,
                    itemBuilder: (context, index) {
                      // Final card: location, due date and payment.
                      if (index == bagItems.length) {
                        return Card(
                          margin: const EdgeInsets.only(top: 12),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.location_on_outlined,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Delivery or Pickup Location',
                                      style: textTheme.titleSmall,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                TextField(
                                  style: textTheme.bodyMedium,
                                  controller: _locationController,
                                  decoration: InputDecoration(
                                    isDense: true,
                                    hintStyle: textTheme.bodySmall,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 12,
                                    ),
                                    hintText: 'Enter street, building, or pickup note...',
                                  ),
                                ),
                                const SizedBox(height: 18),
                                Row(
                                  children: [
                                    const Icon(Icons.calendar_today, size: 18),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Return Date',
                                      style: textTheme.titleSmall,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Material(
                                  borderRadius: BorderRadius.circular(14),
                                  color: cs.secondaryContainer,
                                  clipBehavior: Clip.antiAlias,
                                  child: InkWell(
                                    onTap: _isSubmitting ? null : _pickDueDate,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 13,
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            _formatDate(_selectedDueDate),
                                            style: textTheme.labelLarge
                                                ?.copyWith(
                                                  color:
                                                      cs.onSecondaryContainer,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                          Icon(
                                            Icons.keyboard_arrow_down,
                                            color: cs.onSecondaryContainer,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'The return date can be up to 30 days from today.',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.payments_outlined,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Payment Method',
                                      style: textTheme.titleSmall,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 13,
                                  ),
                                  decoration: BoxDecoration(
                                    color: cs.surfaceContainerHighest,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.money,
                                        color: cs.onSurfaceVariant,
                                      ),
                                      const SizedBox(width: 10),
                                      Text('Cash', style: textTheme.bodyMedium),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      final item = bagItems[index];
                      final book = item.book;

                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      book.title,
                                      style: textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${book.author} | \$${book.price.toStringAsFixed(2)}',
                                      style: textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: _isSubmitting
                                    ? null
                                    : () {
                                        ref
                                            .read(borrowBagProvider.notifier)
                                            .removeAt(index);
                                      },
                                icon: const Icon(Icons.close),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(16, 8, 16, bottomSpace),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: cs.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: cs.outlineVariant),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total Fee',
                              style: textTheme.bodyMedium?.copyWith(
                                color: cs.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '\$${totalFee.toStringAsFixed(2)}',
                              style: textTheme.titleLarge,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: _isSubmitting
                              ? null
                              : () => _confirmBorrow(bagItems, totalFee),
                          child: _isSubmitting
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Confirm Borrow'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
