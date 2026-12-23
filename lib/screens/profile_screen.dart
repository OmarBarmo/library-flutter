import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../mock/mock_data.dart';
import '../providers/auth_provider.dart';
import '../providers/language_provider.dart';
import '../providers/theme_provider.dart';
import 'archive_screen.dart';
import 'favorites_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final themeProvider = context.watch<ThemeProvider>();
    final auth = context.watch<AuthProvider>();
    final lang = context.watch<LanguageProvider>();
    final isAr = lang.isArabic;

    final user = auth.currentUser;
    final userId = user?['id'] as int? ?? 1;
    final profile = MockData.profiles[userId] ?? {};

    return Directionality(
      textDirection: lang.textDirection,
      child: Scaffold(
        backgroundColor: colorScheme.surfaceContainerLowest,
        appBar: AppBar(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          title: Text(isAr ? 'حسابي والإعدادات' : 'Profile & Settings'),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: colorScheme.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${user?['name'] ?? ''}',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${isAr ? 'الهاتف' : 'Phone'}: ${user?['phone'] ?? ''}',
                    style: TextStyle(color: colorScheme.onSurfaceVariant),
                  ),
                  if ((profile['bio'] ?? '').toString().isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      '${profile['bio']}',
                      style: TextStyle(
                        fontSize: 13,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            ListTile(
              tileColor: colorScheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: colorScheme.outlineVariant),
              ),
              leading: Icon(Icons.favorite_rounded, color: colorScheme.error),
              title: Text(
                isAr ? 'قائمة المفضلة' : 'Favorites',
                style: TextStyle(color: colorScheme.onSurface),
              ),
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: colorScheme.onSurfaceVariant,
              ),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FavoritesScreen()),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colorScheme.outlineVariant),
              ),
              child: SwitchListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                secondary: Icon(
                  themeProvider.isDark
                      ? Icons.dark_mode_rounded
                      : Icons.light_mode_rounded,
                  color: colorScheme.primary,
                ),
                title: Text(
                  isAr ? 'مظهر التطبيق' : 'App Theme',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
                subtitle: Text(
                  themeProvider.isDark
                      ? (isAr ? 'الوضع الليلي مفعّل' : 'Dark mode enabled')
                      : (isAr ? 'الوضع النهاري مفعّل' : 'Light mode enabled'),
                  style: TextStyle(color: colorScheme.onSurfaceVariant),
                ),
                value: themeProvider.isDark,
                onChanged: themeProvider.setDark,
              ),
            ),
            const SizedBox(height: 10),
            ListTile(
              tileColor: colorScheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: colorScheme.outlineVariant),
              ),
              leading: Icon(
                Icons.inventory_2_rounded,
                color: colorScheme.primary,
              ),
              title: Text(
                isAr ? 'أرشيف الكتب المستعارة' : 'Borrow Archive',
                style: TextStyle(color: colorScheme.onSurface),
              ),
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: colorScheme.onSurfaceVariant,
              ),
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
                  backgroundColor: colorScheme.error,
                  foregroundColor: colorScheme.onError,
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