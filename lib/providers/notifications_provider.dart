import 'package:flutter/material.dart';
import '../mock/mock_data.dart';

class NotificationsProvider extends ChangeNotifier {
  final List _items = List .from(
  MockData.notifications.map((n) => Map<String, dynamic>.from(n)),
  );

  List forUser(int? userId) {
  if (userId == null) return [];
  return _items.where((n) => n['user_id'] == userId).toList();
  }

  int unreadCount(int? userId) {
  return forUser(userId).where((n) => n['is_read'] != true).length;
  }

  void markAsRead(int id) {
  final index = _items.indexWhere((n) => n['id'] == id);
  if (index == -1) return;
  _items[index]['is_read'] = true;
  notifyListeners();
  }
}