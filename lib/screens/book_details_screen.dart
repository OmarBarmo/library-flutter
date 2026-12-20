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
    const primaryBlue = Color(0xFF0284C7);
    const bgSlate = Color(0xFFF8FAFC);

    final booksProvider = context.watch<BooksProvider>();
    final lang = context.watch<LanguageProvider>();
    final isAr = lang.isArabic;

    final book = booksProvider.favoriteBooks
        .cast ()
        .firstWhere(
          (b) => b['id'] == bookId,
      orElse: () => booksProvider.filteredBooks
          .cast ()
          .firstWhere((b) => b['id'] == bookId, orElse: () => {}),
    );

    final isFav = book['is_favorite'] == true;
    final defaultReturn = CartProvider.defaultReturnDate();

    return Directionality(
      textDirection: lang.textDirection,
      child: Scaffold(
        backgroundColor: bgSlate,
        appBar: AppBar(
          backgroundColor: primaryBlue,
          foregroundColor: Colors.white,
          title: Text(isAr ? 'تفاصيل الكتاب' : 'Book Details'),
          actions: [
            IconButton(
              onPressed: () => booksProvider.toggleFavorite(bookId),
              icon: Icon(
                isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: isFav ? const Color(0xFFFDA4AF) : Colors.white,
              ),
            ),
          ],
        ),
        body: book.isEmpty
            ? Center(
          child: Text(isAr ? 'الكتاب غير متوفر' : 'Book not found'),
        )
            : SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 180,
                decoration: BoxDecoration(
                  color: primaryBlue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: const Icon(
                  Icons.menu_book_rounded,
                  size: 74,
                  color: primaryBlue,
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${book['category']}',
                      style: const TextStyle(
                        color: primaryBlue,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${book['title']}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isAr
                          ? 'المؤلف: ${book['author']}'
                          : 'Author: ${book['author']}',
                      style: const TextStyle(color: Color(0xFF64748B)),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      '${book['description']}',
                      style: const TextStyle(
                        color: Color(0xFF334155),
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: _MetaTile(
                            label: isAr ? 'السعر' : 'Price',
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
                    _MetaTile(
                      label: isAr
                          ? 'موعد الإرجاع الافتراضي (بعد شهر)'
                          : 'Default return date (+1 month)',
                      value: defaultReturn,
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
                    messenger.clearSnackBars(); // يقطع أي إشعار قديم فوراً بدل ما يتراكم
                    messenger.showSnackBar(
                      SnackBar(
                        behavior: SnackBarBehavior.floating,
                        duration: const Duration(milliseconds: 1200), // سريع (1.2 ثانية)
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
                    backgroundColor: primaryBlue,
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
                  color: isFav ? const Color(0xFFE11D48) : primaryBlue,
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
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
          ),
        ],
      ),
    );
  }
}