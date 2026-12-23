import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/books_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/language_provider.dart';
import 'cart_screen.dart';

class BookDetailsScreen extends StatelessWidget {
  final int bookId;

  const BookDetailsScreen({super.key, required this.bookId});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final booksProvider = context.watch<BooksProvider>();
    final lang = context.watch<LanguageProvider>();
    final isAr = lang.isArabic;

    final book = booksProvider.findBookById(bookId) ?? <String, dynamic>{};
    final isFav = book['is_favorite'] == true;

    return Directionality(
      textDirection: lang.textDirection,
      child: Scaffold(
        backgroundColor: colorScheme.surfaceContainerLowest,
        appBar: AppBar(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          title: Text(isAr ? 'تفاصيل الكتاب' : 'Book Details'),
          actions: [
            IconButton(
              onPressed: () => booksProvider.toggleFavorite(bookId),
              icon: Icon(
                isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: isFav ? colorScheme.errorContainer : colorScheme.onPrimary,
              ),
            ),
          ],
        ),
        body: book.isEmpty
            ? Center(
          child: Text(
            isAr ? 'الكتاب غير متوفر' : 'Book not found',
            style: TextStyle(color: colorScheme.onSurfaceVariant),
          ),
        )
            : SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 180,
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: colorScheme.outlineVariant),
                ),
                child: Icon(
                  Icons.menu_book_rounded,
                  size: 74,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: colorScheme.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${book['category']}',
                      style: TextStyle(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${book['title']}',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isAr
                          ? 'المؤلف: ${book['author']}'
                          : 'Author: ${book['author']}',
                      style: TextStyle(color: colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      '${book['description']}',
                      style: TextStyle(
                        color: colorScheme.onSurface,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: _MetaTile(
                            label: isAr
                                ? 'سعر الاستعارة (موحد)'
                                : 'Borrow Price (Fixed)',
                            value: isAr
                                ? '${book['price']} ل.س'
                                : '${book['price']} SYP',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _MetaTile(
                            label: isAr ? 'المتوفر' : 'Available',
                            value: isAr
                                ? '${book['quantity']} نسخ'
                                : '${book['quantity']} copies',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _MetaTile(
                            label: isAr
                                ? 'تاريخ إضافة الكتاب'
                                : 'Date Added',
                            value: '${book['created_at'] ?? '-'}',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 50,
                child: FilledButton.icon(
                  onPressed: (book['quantity'] as int? ?? 0) <= 0
                      ? null
                      : () {
                    context.read<CartProvider>().addBook(
                      Map<String, dynamic>.from(book),
                    );
                    final messenger = ScaffoldMessenger.of(context);
                    messenger.clearSnackBars();
                    messenger.showSnackBar(
                      SnackBar(
                        behavior: SnackBarBehavior.floating,
                        duration: const Duration(
                          milliseconds: 1200,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        content: Text(
                          isAr
                              ? 'تمت إضافة الكتاب إلى طلبية الاستعارة'
                              : 'Added to borrow cart',
                        ),
                        action: SnackBarAction(
                          label: isAr ? 'السلة' : 'Cart',
                          onPressed: () {
                            messenger.hideCurrentSnackBar();
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const CartScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: colorScheme.primary,
                    foregroundColor: colorScheme.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.add_shopping_cart_rounded),
                  label: Text(
                    isAr
                        ? 'إضافة إلى طلبية الاستعارة'
                        : 'Add to Borrow Cart',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => booksProvider.toggleFavorite(bookId),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(46),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: Icon(
                  isFav
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isFav ? colorScheme.error : colorScheme.primary,
                ),
                label: Text(
                  isFav
                      ? (isAr ? 'إزالة من المفضلة' : 'Remove from Favorites')
                      : (isAr ? 'إضافة إلى المفضلة' : 'Add to Favorites'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaTile extends StatelessWidget {
  final String label;
  final String value;

  const _MetaTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 11, color: colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}