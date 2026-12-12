import 'package:flutter/material.dart';



enum OrderStage {
  preparing('Preparing'),
  shipped('Shipped'),
  received('Received');

  final String label;
  const OrderStage(this.label);
}

class OrderBookEntry {
  final String title;
  final DateTime returnDate;

  const OrderBookEntry({
    required this.title,
    required this.returnDate,
  });
}

class BorrowOrder {
  final String id;
  final double totalFee;
  final bool isPaid;
  final List<OrderBookEntry> books;
  final String location;
  final String paymentMethod;
  final OrderStage stage;
  final bool isArchived;

  const BorrowOrder({
    required this.id,
    required this.totalFee,
    required this.isPaid,
    required this.books,
    required this.location,
    required this.paymentMethod,
    required this.stage,
    this.isArchived = false,
  });
}