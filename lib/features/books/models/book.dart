import 'package:flutter/material.dart';

class Book {
 final int? id;
  final String? title;
  final String? author;
 final String? category;
 final double? price;
 final int? stockLeft;
final Color? colorCover;


 const Book ({required this.id,required this.title,required this.author,
              required this.category,required this.price,required this.stockLeft,
              required this.colorCover});

}