//temporary RIDA

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Placeholder until the orders/borrow-bag feature wires real cart state.
class BorrowBagCountNotifier extends Notifier<int> {
  @override
  int build() => 1;

  void setCount(int count) => state = count;
}

final borrowBagCountProvider =
    NotifierProvider<BorrowBagCountNotifier, int>(BorrowBagCountNotifier.new);