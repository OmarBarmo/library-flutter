import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/books_provider.dart';
import '../providers/language_provider.dart';
import 'book_details_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final booksProvider = context.watch<BooksProvider>();
    final lang = context.watch<LanguageProvider>();
    final isAr = lang.isArabic;
    final favorites = booksProvider.favoriteBooks;

    return Directionality(
      textDirection: lang.textDirection,
      child: Scaffold(
        backgroundColor: colorScheme.surfaceContainerLowest,
        appBar: AppBar(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          title: Text(isAr ? 'قائمة المفضلة' : 'Favorites'),
        ),
        body: favorites.isEmpty
            ? Center(
          child: Text(
            isAr ? 'لا توجد كتب في المفضلة' : 'No favorite books yet',
            style: TextStyle(color: colorScheme.onSurfaceVariant),
          ),
        )
            : ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: favorites.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final book = Map<String, dynamic>.from(favorites[index]);
            final bookId = book['id'] as int;

            return ListTile(
              tileColor: colorScheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: colorScheme.outlineVariant),
              ),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BookDetailsScreen(bookId: bookId),
                ),
              ),
              leading: Icon(
                Icons.menu_book_rounded,
                color: colorScheme.primary,
              ),
              title: Text(
                '${book['title']}',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
              ),
              subtitle: Text(
                '${book['author']} • ${book['price']} ${isAr ? 'ل.س' : 'SYP'}',
                style: TextStyle(color: colorScheme.onSurfaceVariant),
              ),
              trailing: IconButton(
                onPressed: () => booksProvider.toggleFavorite(bookId),
                icon: Icon(
                  Icons.favorite_rounded,
                  color: colorScheme.error,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}