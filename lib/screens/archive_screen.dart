import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/language_provider.dart';
import '../providers/orders_provider.dart';
import '../widgets/order_status_badge.dart';

class ArchiveScreen extends StatefulWidget {
  const ArchiveScreen({super.key});

  @override
  State<ArchiveScreen> createState() => _ArchiveScreenState();
}

class _ArchiveScreenState extends State<ArchiveScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF0284C7);
    const bgSlate = Color(0xFFF8FAFC);

    final auth = context.watch<AuthProvider>();
    final ordersProvider = context.watch<OrdersProvider>();
    final lang = context.watch<LanguageProvider>();
    final isAr = lang.isArabic;

    final userId = auth.currentUser?['id'] as int?;
    final archived = ordersProvider.archiveOrdersForUser(userId).where((order) {
      if (_query.trim().isEmpty) return true;
      final q = _query.toLowerCase();
      final items = List .from(order['items'] as List? ?? []);
      final matchOrder = order['id'].toString().contains(q);
      final matchBook = items.any(
            (i) => i['title'].toString().toLowerCase().contains(q),
      );
      return matchOrder || matchBook;
    }).toList();

    return Directionality(
      textDirection: lang.textDirection,
      child: Scaffold(
        backgroundColor: bgSlate,
        appBar: AppBar(
          backgroundColor: primaryBlue,
          foregroundColor: Colors.white,
          title: Text(
            isAr ? 'أرشيف الكتب المستعارة (عرض فقط)' : 'Archive (Read-only)',
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: isAr
                      ? 'ابحث في الأرشيف برقم الطلب أو اسم الكتاب...'
                      : 'Search archive by order # or book...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            Expanded(
              child: archived.isEmpty
                  ? Center(
                child: Text(
                  isAr ? 'لا توجد سجلات في الأرشيف' : 'No archived orders',
                  style: const TextStyle(color: Color(0xFF64748B)),
                ),
              )
                  : ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                itemCount: archived.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final order = archived[index];
                  final items = List.from(
                    order['items'] as List? ?? [],
                  );
                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${isAr ? 'طلب' : 'Order'} #${order['id']}',
                              style: const TextStyle(fontWeight: FontWeight.w800),
                            ),
                            OrderStatusBadge(status: '${order['status']}'),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${order['created_at']} • ${order['payment_status']}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...items.map(
                              (item) => Text(
                            '• ${item['title']} (إرجاع: ${item['return_date']})',
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}