import 'package:flutter/material.dart';
import '../mock/mock_data.dart';

class OrdersProvider extends ChangeNotifier {
  final List _orders = MockData.orders
      .map(
  (o) => <String, dynamic>{
  ...o,
  'items': List .from(
  (o['items'] as List).map((i) => Map<String, dynamic>.from(i as Map)),
  ),
  },
  )
      .toList();

  List ordersForUser(int? userId) {
  if (userId == null) return [];
  return _orders
      .where((o) => o['user_id'] == userId && o['status'] != 'ملغاة')
      .toList();
  }

  List  archiveOrdersForUser(int? userId) {
  if (userId == null) return [];
  return _orders.where((o) {
  if (o['user_id'] != userId) return false;
  final status = o['status'].toString();
  return status == 'مستلمة' || status == 'ملغاة' || status == 'منتهية';
  }).toList();
  }

  Map<String, dynamic>? findOrderById(int? orderId) {
  if (orderId == null) return null;
  try {
  return _orders.firstWhere((o) => o['id'] == orderId);
  } catch (_) {
  return null;
  }
  }

  int createOrder({
  required int userId,
  required String locationInfo,
  required List  cartItems,
  String paymentInfo = '',
  }) {
  final nextId = _orders.isEmpty
  ? 101
      : (_orders.map((o) => o['id'] as int).reduce((a, b) => a > b ? a : b)) +
  1;

  final now = DateTime.now();
  final createdAt =
  '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

  final orderItems = cartItems
      .map(
  (item) => <String, dynamic>{
  'order_id': nextId,
  'book_id': item['book_id'],
  'title': item['title'],
  'quantity': item['quantity'],
  'unit_price': item['unit_price'],
  'return_date': item['return_date'],
  },
  )
      .toList();

  _orders.insert(0, <String, dynamic>{
  'id': nextId,
  'user_id': userId,
  'status': 'قيد التحضير',
  'payment_status': 'غير مدفوع',
  'location_info': locationInfo.trim(),
  'payment_info': paymentInfo,
  'created_at': createdAt,
  'items': orderItems,
  });

  notifyListeners();
  return nextId;
  }
}