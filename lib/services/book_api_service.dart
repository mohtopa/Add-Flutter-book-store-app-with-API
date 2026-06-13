import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product.dart';

class BookApiService {
  BookApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const Map<String, String> _categoryQueries = {
    'كتب دينية': 'islam quran hadith religion',
    'كتب فلسفية': 'philosophy logic ethics',
    'كتب علمية': 'biology physics chemistry astronomy science',
    'كتب أدبية': 'literature poetry novel stories',
    'كتب تاريخية': 'history civilization ancient world history',
  };

  Future<List<Product>> fetchBooks() async {
    final List<Future<List<Product>>> requests = _categoryQueries.entries.map(
      (entry) async {
        try {
          return await _fetchBooksByQuery(entry);
        } catch (_) {
          return <Product>[];
        }
      },
    ).toList();

    final List<List<Product>> results = await Future.wait(requests);
    final List<Product> books = results.expand((list) => list).toList();

    if (books.isEmpty) {
      throw Exception('تعذر تحميل الكتب من المصدر الخارجي');
    }

    return books;
  }

  Future<List<Product>> _fetchBooksByQuery(
    MapEntry<String, String> category,
  ) async {
    final Uri url = Uri.https(
      'openlibrary.org',
      '/search.json',
      {
        'q': category.value,
        'language': 'eng',
        'fields': 'key,title,author_name,cover_i,subject',
        'limit': '20',
      },
    );

    final http.Response response = await _client
        .get(
          url,
          headers: const {
            'Accept': 'application/json',
          },
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('فشل تحميل الكتب');
    }

    final dynamic decoded = jsonDecode(utf8.decode(response.bodyBytes));

    if (decoded is! Map<String, dynamic>) {
      throw Exception('صيغة البيانات غير صحيحة');
    }

    final dynamic docs = decoded['docs'];

    if (docs is! List) {
      return <Product>[];
    }

    final List<Product> books = docs
        .whereType<Map<String, dynamic>>()
        .where((book) {
          final String? title = book['title']?.toString().trim();
          final dynamic cover = book['cover_i'];

          if (title == null || title.isEmpty || cover == null) {
            return false;
          }

          return !_isBadResult(title);
        })
        .map(
          (bookJson) => Product.fromOpenLibrary(
            bookJson,
            category: category.key,
          ),
        )
        .take(6)
        .toList();

    return books;
  }

  bool _isBadResult(String title) {
    final String lowerTitle = title.toLowerCase();

    final List<String> blockedWords = [
      'journal',
      'magazine',
      'report',
      'newsletter',
      'annual',
      'proceedings',
      'catalog',
      'index',
      'bibliography',
      'manual',
      'guide to periodicals',
    ];

    return blockedWords.any((word) => lowerTitle.contains(word));
  }
}