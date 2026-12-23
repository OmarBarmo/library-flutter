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
    final colorScheme = Theme.of(context).colorScheme;
    final auth = context.watch<AuthProvider>();
    final ordersProvider = context.watch<OrdersProvider>();
    final lang = context.watch<LanguageProvider>();
    final isAr = lang.isArabic;

    final userId = auth.currentUser?['id'] as int?;
    final archived = ordersProvider.archiveOrdersForUser(userId).where((order) {
      if (_query.trim().isEmpty) return true;
      final q = _query.toLowerCase();
      final items = List.from(order['items'] as List? ?? []);
      final matchOrder = order['id'].toString().contains(q);
      final matchBook = items.any(
            (i) => i['title'].toString().toLowerCase().contains(q),
      );
      return matchOrder || matchBook;
    }).toList();

    return Directionality(
      textDirection: lang.textDirection,
      child: Scaffold(
        backgroundColor: colorScheme.surfaceContainerLowest,
        appBar: AppBar(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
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
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  filled: true,
                  fillColor: colorScheme.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: colorScheme.outlineVariant),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: colorScheme.outlineVariant),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: colorScheme.primary,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: archived.isEmpty
                  ? Center(
                child: Text(
                  isAr ? 'لا توجد سجلات في الأرشيف' : 'No archived orders',
                  style: TextStyle(color: colorScheme.onSurfaceVariant),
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
                      color: colorScheme.surface,
                      border: Border.all(color: colorScheme.outlineVariant),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${isAr ? 'طلب' : 'Order'} #${order['id']}',
                              style: TextStyle(
                                color: colorScheme.onSurface,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            OrderStatusBadge(status: '${order['status']}'),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${order['created_at']} • ${order['payment_status']}',
                          style: TextStyle(
                            fontSize: 12,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...items.map(
                              (item) => Text(
                            '• ${item['title']} (إرجاع: ${item['return_date']})',
                            style: TextStyle(
                              fontSize: 13,
                              color: colorScheme.onSurface,
                            ),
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