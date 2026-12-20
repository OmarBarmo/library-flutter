import 'package:flutter/material.dart';
import '../mock/mock_data.dart';

class BooksProvider extends ChangeNotifier {
  String selectedCategory = 'الكل';
  String searchQuery = '';

  List <String> get categories => MockData.categories;

  List get allBooks =>
      MockData.books.map((b) => Map<String, dynamic>.from(b)).toList();

  List get filteredBooks {
    return MockData.books
        .where((book) {
      final matchCategory =
          selectedCategory == 'الكل' || book['category'] == selectedCategory;

      final title = book['title'].toString().toLowerCase();
      final author = book['author'].toString().toLowerCase();
      final query = searchQuery.toLowerCase();

      final matchSearch = title.contains(query) || author.contains(query);

      return matchCategory && matchSearch;
    })
        .map((b) => Map<String, dynamic>.from(b))
        .toList();
  }

  List get favoriteBooks {
    return MockData.books
        .where((b) => b['is_favorite'] == true)
        .map((b) => Map<String, dynamic>.from(b))
        .toList();
  }

  Map<String, dynamic>? findBookById(int bookId) {
    try {
      final found = MockData.books.firstWhere((b) => b['id'] == bookId);
      return Map<String, dynamic>.from(found);
    } catch (_) {
      return null;
    }
  }

  void selectCategory(String category) {
    selectedCategory = category;
    notifyListeners();
  }

  void search(String query) {
    searchQuery = query;
    notifyListeners();
  }

  void toggleFavorite(int bookId) {
    final index = MockData.books.indexWhere((b) => b['id'] == bookId);
    if (index != -1) {
      final current = MockData.books[index]['is_favorite'] == true;
      MockData.books[index]['is_favorite'] = !current;
      notifyListeners();
    }
  }
}