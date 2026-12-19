import 'package:flutter/material.dart';

class CartProvider extends ChangeNotifier {
  final List items = [];

  int get totalPrice {
    int total = 0;
    for (var item in items) {
      total += (item['price'] as int);
    }
    return total;
  }

  void addBook(Map<String, dynamic> book) {
    final exists = items.any((item) => item['id'] == book['id']);
    if (!exists) {
      items.add(book);
      notifyListeners();
    }
  }

  void removeBook(int bookId) {
    items.removeWhere((item) => item['id'] == bookId);
    notifyListeners();
  }

  void clearCart() {
    items.clear();
    notifyListeners();
  }
}