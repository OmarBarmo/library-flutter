import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/language_provider.dart';
import '../providers/notifications_provider.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF0284C7);
    const bgSlate = Color(0xFFF8FAFC);

    final auth = context.watch<AuthProvider>();
    final notifProvider = context.watch<NotificationsProvider>();
    final lang = context.watch<LanguageProvider>();
    final isAr = lang.isArabic;

    final userId = auth.currentUser?['id'] as int?;
    final list = notifProvider.forUser(userId);

    return Directionality(
      textDirection: lang.textDirection,
      child: Scaffold(
        backgroundColor: bgSlate,
        appBar: AppBar(
          backgroundColor: primaryBlue,
          foregroundColor: Colors.white,
          title: Text(isAr ? 'الإشعارات' : 'Notifications'),
        ),
        body: list.isEmpty
            ? Center(
          child: Text(
            isAr ? 'لا توجد إشعارات' : 'No notifications',
            style: const TextStyle(color: Color(0xFF64748B)),
          ),
        )
            : ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: list.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final n = list[index];
            final isRead = n['is_read'] == true;
            return ListTile(
              onTap: () => notifProvider.markAsRead(n['id'] as int),
              tileColor: isRead ? Colors.white : const Color(0xFFF0F9FF),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: isRead
                      ? const Color(0xFFE2E8F0)
                      : primaryBlue.withValues(alpha: 0.35),
                ),
              ),
              leading: Icon(
                isRead
                    ? Icons.notifications_none_rounded
                    : Icons.notifications_active_rounded,
                color: primaryBlue,
              ),
              title: Text(
                '${n['title']}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text('${n['message']}\n${n['created_at']}'),
              isThreeLine: true,
            );
          },
        ),
      ),
    );
  }
}