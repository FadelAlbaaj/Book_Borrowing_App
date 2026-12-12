import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:book_borrowing_app/core/constants/app_colors.dart';
import 'package:book_borrowing_app/features/bag/models/bag_item.dart';
import 'package:book_borrowing_app/features/bag/providers/borrow_bag_provider.dart';
import 'package:book_borrowing_app/features/orders/models/borrow_order.dart';
import 'package:book_borrowing_app/features/orders/providers/orders_provider.dart';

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
    return '$day/$month/$year';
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

void _confirmBorrow(List<BagItem> bagItems, double totalFee) {
   
    final orderNumber = DateTime.now().millisecondsSinceEpoch % 9000 + 1000;
    final locationText = _locationController.text.trim().isEmpty
        ? 'Jaramana, Rif Dimashq — Building 12'
        : _locationController.text.trim();

    final newOrder = BorrowOrder(
      id: '#$orderNumber',
      totalFee: totalFee,
      isPaid: _selectedPayment == 'Syriatel Cash',
      location: locationText,
      paymentMethod: _selectedPayment,
      stage: OrderStage.preparing,
      isArchived: false,
      books: bagItems
          .map(
            (item) => OrderBookEntry(
              title: item.book.title ?? 'Untitled Book',
              returnDate: item.returnDate,
            ),
          )
          .toList(),
    );

    ref.read(ordersProvider.notifier).addOrder(newOrder);
   // debugPrint('ORDERS AFTER ADD: ${ref.read(ordersProvider).length}');
    ref.read(borrowBagProvider.notifier).clear();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Borrow confirmed (${bagItems.length} ${bagItems.length == 1 ? 'item' : 'items'}) • $_selectedPayment',
        ),
      ),
    );
    //Navigator.pushNamed(context, '/order');
  }

  @override
  void dispose() {
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bagItems = ref.watch(borrowBagProvider);
    final bool isEmpty = bagItems.isEmpty;
    final double totalFee = bagItems.fold<double>(
      0.0,
      (sum, item) => sum + (item.book.price ?? 0.0),
    );

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Borrow Bag', style: textTheme.titleLarge),
                Text(
                  'Set return dates, location & payment',
                  style: textTheme.titleSmall,
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.secondary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${bagItems.length} ${bagItems.length == 1 ? 'book' : 'books'}',
                style: textTheme.labelMedium,
              ),
            ),
          ],
        ),
      ),
      body: isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.auto_stories_rounded,
                      size: 56,
                      color: Color(0xFF9E6B5B),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Your borrow bag is empty',
                      textAlign: TextAlign.center,
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Browse Lumen and add books to set return dates.',
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.maybePop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF9E6B5B),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                        ),
                        child: const Text(
                          'Browse Books',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: bagItems.length + 1,
              itemBuilder: (context, index) {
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
                              const Icon(Icons.location_on_outlined, size: 18),
                              const SizedBox(width: 6),
                              Text(
                                'Delivery / Pickup Location',
                                style: textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _locationController,
                            decoration: InputDecoration(
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              const Icon(Icons.credit_card, size: 18),
                              const SizedBox(width: 6),
                              Text(
                                'Payment Information',
                                style: textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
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
                                    child: Text(method),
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
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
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
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    book.title ?? '',
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${book.author ?? ''} • \$${(book.price ?? 0).toStringAsFixed(2)}',
                                    style: textTheme.bodyMedium,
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
                        InkWell(
                          onTap: () => _pickReturnDate(index, item),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.secondary.withValues(alpha: 0.35),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.calendar_today, size: 16),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Return date',
                                      style: textTheme.bodyMedium,
                                    ),
                                  ],
                                ),
                                Row(
                                  children: [
                                    Text(
                                      _formatDate(item.returnDate),
                                      style: textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    const Icon(
                                      Icons.keyboard_arrow_down,
                                      size: 18,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      bottomNavigationBar: isEmpty
          ? null
          : SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.onPrimary,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 10,
                      offset: const Offset(0, -3),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total Fee',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '\$${totalFee.toStringAsFixed(2)}',
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => _confirmBorrow(bagItems, totalFee),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Confirm Borrow'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}