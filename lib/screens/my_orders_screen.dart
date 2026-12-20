import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/language_provider.dart';
import '../providers/orders_provider.dart';
import '../widgets/order_status_badge.dart';

class MyOrdersScreen extends StatelessWidget {
  const MyOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF0284C7);
    const bgSlate = Color(0xFFF8FAFC);

    final auth = context.watch<AuthProvider>();
    final ordersProvider = context.watch<OrdersProvider>();
    final lang = context.watch<LanguageProvider>();
    final isAr = lang.isArabic;

    final userId = auth.currentUser?['id'] as int?;
    final orders = ordersProvider.ordersForUser(userId);

    return Directionality(
      textDirection: lang.textDirection,
      child: Scaffold(
        backgroundColor: bgSlate,
        appBar: AppBar(
          backgroundColor: primaryBlue,
          foregroundColor: Colors.white,
          title: Text(isAr ? 'طلباتي (عرض فقط)' : 'My Orders (Read-only)'),
        ),
        body: orders.isEmpty
            ? Center(
          child: Text(
            isAr ? 'لا توجد طلبات حالية' : 'No active orders',
            style: const TextStyle(color: Color(0xFF64748B)),
          ),
        )
            : ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: orders.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final order = orders[index];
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
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                      OrderStatusBadge(status: '${order['status']}'),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${isAr ? 'التاريخ' : 'Date'}: ${order['created_at']} • ${order['location_info']}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const Divider(height: 18),
                  ...items.map(
                        (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '${item['title']} × ${item['quantity']}',
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                          Text(
                            '${isAr ? 'إرجاع' : 'Return'}: ${item['return_date']}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: primaryBlue,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}