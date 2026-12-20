import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../mock/mock_data.dart';
import '../providers/auth_provider.dart';
import '../providers/language_provider.dart';
import 'archive_screen.dart';
import 'favorites_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF0284C7);
    const bgSlate = Color(0xFFF8FAFC);

    final auth = context.watch<AuthProvider>();
    final lang = context.watch<LanguageProvider>();
    final isAr = lang.isArabic;

    final user = auth.currentUser;
    final userId = user?['id'] as int? ?? 1;
    final profile = MockData.profiles[userId] ?? {};

    return Directionality(
      textDirection: lang.textDirection,
      child: Scaffold(
        backgroundColor: bgSlate,
        appBar: AppBar(
          backgroundColor: primaryBlue,
          foregroundColor: Colors.white,
          title: Text(isAr ? 'حسابي والإعدادات' : 'Profile & Settings'),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${user?['name'] ?? ''}',
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${isAr ? 'الهاتف' : 'Phone'}: ${user?['phone'] ?? ''}',
                    style: const TextStyle(color: Color(0xFF64748B)),
                  ),
                  if ((profile['bio'] ?? '').toString().isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      '${profile['bio']}',
                      style: const TextStyle(fontSize: 13),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            ListTile(
              tileColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              leading: const Icon(Icons.favorite_rounded, color: Color(0xFFE11D48)),
              title: Text(isAr ? 'قائمة المفضلة' : 'Favorites'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FavoritesScreen()),
              ),
            ),
            const SizedBox(height: 10),
            ListTile(
              tileColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              leading: const Icon(Icons.inventory_2_rounded, color: primaryBlue),
              title: Text(isAr ? 'أرشيف الكتب المستعارة' : 'Borrow Archive'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ArchiveScreen()),
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              height: 48,
              child: FilledButton.icon(
                onPressed: () {
                  auth.logout();
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFDC2626),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.logout_rounded),
                label: Text(isAr ? 'تسجيل الخروج' : 'Logout'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}