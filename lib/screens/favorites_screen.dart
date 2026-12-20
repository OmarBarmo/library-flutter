import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/books_provider.dart';
import '../providers/language_provider.dart';
import 'book_details_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF0284C7);
    const bgSlate = Color(0xFFF8FAFC);

    final booksProvider = context.watch<BooksProvider>();
    final lang = context.watch<LanguageProvider>();
    final isAr = lang.isArabic;
    final favorites = booksProvider.favoriteBooks;

    return Directionality(
      textDirection: lang.textDirection,
      child: Scaffold(
        backgroundColor: bgSlate,
        appBar: AppBar(
          backgroundColor: primaryBlue,
          foregroundColor: Colors.white,
          title: Text(isAr ? 'قائمة المفضلة' : 'Favorites'),
        ),
        body: favorites.isEmpty
            ? Center(
          child: Text(
            isAr ? 'لا توجد كتب في المفضلة' : 'No favorite books yet',
            style: const TextStyle(color: Color(0xFF64748B)),
          ),
        )
            : ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: favorites.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final book = Map<String, dynamic>.from(favorites[index]);
            final bookId = book['id'] as int;

            return ListTile(
              tileColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BookDetailsScreen(bookId: bookId),
                ),
              ),
              leading: const Icon(Icons.menu_book_rounded, color: primaryBlue),
              title: Text(
                '${book['title']}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text('${book['author']} • ${book['price']} ل.س'),
              trailing: IconButton(
                onPressed: () => booksProvider.toggleFavorite(bookId),
                icon: const Icon(Icons.favorite_rounded, color: Color(0xFFE11D48)),
              ),
            );
          },
        ),
      ),
    );
  }
}