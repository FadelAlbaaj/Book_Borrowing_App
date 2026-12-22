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
    text: 'Jaramana, Rif Dimashq — Building 12',
  );

  final List<String> _paymentMethods = const [
    'Cash on Delivery',
    'Syriatel Cash',
    'Card on Pickup',
  ];
  String _selectedPayment = 'Cash on Delivery';

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$year/$month/$day';
  }

  Future<void> _pickReturnDate(int index, BagItem currentItem) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: currentItem.returnDate.isAfter(now)
          ? currentItem.returnDate
          : now,
      firstDate: now,
      lastDate: DateTime(now.year + 2),
    );

    if (picked != null) {
      ref.read(borrowBagProvider.notifier).updateReturnDate(index, picked);
    }
  }

  Future<void> _confirmBorrow(List<BagItem> bagItems, double totalFee) async {
    if (bagItems.isEmpty) return;

    final locationText = _locationController.text.trim();
    if (locationText.isEmpty) {
      showLumenSnackBar(
        context,
        message: 'Please enter a delivery or pickup address.',
        isError: true,
      );
      return;
    }

    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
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
            Text('Payment: $_selectedPayment', style: textTheme.bodySmall),
          ],
        ),
        actions: [
          Center(
            child: TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final createdOrder = ref
        .read(ordersProvider.notifier)
        .createOrder(
          items: bagItems,
          location: locationText,
          paymentMethod: _selectedPayment,
        );

    ref.read(borrowBagProvider.notifier).clear();

    showLumenSnackBar(
      context,
      message: 'Order ${createdOrder.id} confirmed - $_selectedPayment',
      icon: Icons.check_circle_outline_rounded,
    );

    // Navigate to Orders tab (index 1)
    ref.read(bottomNavIndexProvider.notifier).setIndex(1);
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
    final bool isEmpty = bagItems.isEmpty;
    final double totalFee = bagItems.fold<double>(
      0.0,
      (sum, item) => sum + item.book.price,
    );
    final double bottomSpace = MediaQuery.paddingOf(context).bottom;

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
                  'Review return dates, location & payment',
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
                      'Explore the shelves and add books you’d like to borrow.',
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: () {
                        // Go Home (index 2)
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
                    padding: EdgeInsets.all(16),
                    itemCount: bagItems.length + 1,
                    itemBuilder: (context, index) {
                      if (index == bagItems.length) {
                        return Card(
                          margin: const EdgeInsets.only(top: 12),
                          child: Padding(
                            padding: EdgeInsets.all(14),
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
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    const Icon(Icons.credit_card, size: 18),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Payment Method',
                                      style: textTheme.titleSmall,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                DropdownButtonFormField<String>(
                                  initialValue: _selectedPayment,
                                  items: _paymentMethods
                                      .map(
                                        (method) => DropdownMenuItem(
                                          value: method,
                                          child: Text(
                                            method,
                                            style: textTheme.bodyMedium,
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (value) {
                                    if (value != null) {
                                      setState(() {
                                        _selectedPayment = value;
                                      });
                                    }
                                  },
                                  decoration: InputDecoration(
                                    isDense: true,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 12,
                                    ),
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
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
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
                                    onPressed: () {
                                      ref
                                          .read(borrowBagProvider.notifier)
                                          .removeAt(index);
                                    },
                                    icon: const Icon(Icons.close),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Material(
                                borderRadius: BorderRadius.circular(14),
                                color: cs.secondaryContainer,
                                clipBehavior: Clip.antiAlias,
                                child: InkWell(
                                  onTap: () => _pickReturnDate(index, item),
                                  borderRadius: BorderRadius.circular(10),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: cs.secondaryContainer,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.calendar_today,
                                              size: 16,
                                              color: cs.onSecondaryContainer,
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              'Return by',
                                              style: textTheme.bodyMedium
                                                  ?.copyWith(
                                                    color:
                                                        cs.onSecondaryContainer,
                                                  ),
                                            ),
                                          ],
                                        ),
                                        Row(
                                          children: [
                                            Text(
                                              _formatDate(item.returnDate),
                                              style: textTheme.labelLarge
                                                  ?.copyWith(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w600,
                                                    color:
                                                        cs.onSecondaryContainer,
                                                  ),
                                            ),
                                            const SizedBox(width: 6),
                                            Icon(
                                              Icons.keyboard_arrow_down,
                                              size: 18,
                                              color: cs.onSecondaryContainer,
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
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
                          onPressed: () => _confirmBorrow(bagItems, totalFee),
                          child: const Text('Confirm Borrow'),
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
