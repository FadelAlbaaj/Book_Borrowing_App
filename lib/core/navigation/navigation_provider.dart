import 'package:flutter_riverpod/flutter_riverpod.dart';
//import 'package:flutter/material.dart';

//final navigatorKey = GlobalKey<NavigatorState>();
class BottomNavNotifier extends Notifier<int> {
  @override
  int build() => 2; // Center (Home)

  void setIndex(int index) {
    if (state != index) state = index;
  }
}

final bottomNavIndexProvider = NotifierProvider<BottomNavNotifier, int>(
  BottomNavNotifier.new,
);
