import 'package:flutter/material.dart';

class CartProvider extends ChangeNotifier {
  final List items = [];

  static String defaultReturnDate() {
    final now = DateTime.now();
    final target = DateTime(now.year, now.month + 1, now.day);
    final y = target.year.toString().padLeft(4, '0');
    final m = target.month.toString().padLeft(2, '0');
    final d = target.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  int get totalQuantity {
    int sum = 0;
    for (final item in items) {
      sum += (item['quantity'] as int? ?? 1);
    }
    return sum;
  }

  int get totalPrice {
    int total = 0;
    for (final item in items) {
      final qty = item['quantity'] as int? ?? 1;
      final price = item['unit_price'] as int? ?? (item['price'] as int? ?? 0);
      total += qty * price;
    }
    return total;
  }

  void addBook(Map<String, dynamic> book) {
    final bookId = book['id'] as int;
    final maxStock = book['quantity'] as int? ?? 1;
    final index = items.indexWhere((item) => item['book_id'] == bookId);

    if (index != -1) {
      final currentQty = items[index]['quantity'] as int? ?? 1;
      if (currentQty < maxStock) {
        items[index]['quantity'] = currentQty + 1;
        notifyListeners();
      }
      return;
    }

    items.add({
      'book_id': bookId,
      'title': book['title'],
      'author': book['author'],
      'category': book['category'],
      'unit_price': book['price'] as int? ?? 0,
      'max_quantity': maxStock,
      'quantity': 1,
      'return_date': defaultReturnDate(),
    });
    notifyListeners();
  }

  void incrementQuantity(int bookId) {
    final index = items.indexWhere((item) => item['book_id'] == bookId);
    if (index == -1) return;
    final current = items[index]['quantity'] as int? ?? 1;
    final maxStock = items[index]['max_quantity'] as int? ?? current;
    if (current < maxStock) {
      items[index]['quantity'] = current + 1;
      notifyListeners();
    }
  }

  void decrementQuantity(int bookId) {
    final index = items.indexWhere((item) => item['book_id'] == bookId);
    if (index == -1) return;
    final current = items[index]['quantity'] as int? ?? 1;
    if (current > 1) {
      items[index]['quantity'] = current - 1;
      notifyListeners();
    } else {
      removeBook(bookId);
    }
  }

  void updateReturnDate(int bookId, String returnDate) {
    final index = items.indexWhere((item) => item['book_id'] == bookId);
    if (index == -1) return;
    items[index]['return_date'] = returnDate;
    notifyListeners();
  }

  void removeBook(int bookId) {
    items.removeWhere((item) => item['book_id'] == bookId);
    notifyListeners();
  }

  void clearCart() {
    items.clear();
    notifyListeners();
  }
}