import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/books_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/language_provider.dart';
import 'providers/notifications_provider.dart';
import 'providers/orders_provider.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'providers/theme_provider.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => BooksProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(create: (_) => OrdersProvider()),
        ChangeNotifierProvider(create: (_) => NotificationsProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    // const primaryBlue = Color(0xFF0284C7);
    // const backgroundLight = Color(0xFFF8FAFC);

    final auth = context.watch<AuthProvider>();
    final lang = context.watch<LanguageProvider>();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: lang.isArabic ? 'مكتبة الجامعة' : 'University Library',
      locale: lang.locale,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.themeMode,
      // theme: ThemeData(
      //   useMaterial3: true,
      //   scaffoldBackgroundColor: backgroundLight,
      //   colorScheme: ColorScheme.fromSeed(
      //     seedColor: primaryBlue,
      //     primary: primaryBlue,
      //     surface: backgroundLight,
      //   ),
      // ),
      home: auth.isLoggedIn ? const HomeScreen() : const LoginScreen(),
    );
  }
}