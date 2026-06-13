import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/book_api_service.dart';

class ShopProvider extends ChangeNotifier {
  ShopProvider() {
    loadProducts();
  }

  final BookApiService _bookApiService = BookApiService();

  List<Product> _products = List<Product>.from(_fallbackProducts);
  final List<Product> _cartItems = [];
  final List<Product> _favoriteItems = [];

  bool _isLoading = false;
  String? _errorMessage;

  List<Product> get products => List.unmodifiable(_products);
  List<Product> get cartItems => List.unmodifiable(_cartItems);
  List<Product> get favoriteItems => List.unmodifiable(_favoriteItems);

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get cartCount => _cartItems.length;
  int get favoriteCount => _favoriteItems.length;

  double get cartTotal {
    return _cartItems.fold(0.0, (sum, item) => sum + item.price);
  }

  List<String> get categories {
    final uniqueCategories = <String>[];

    for (final product in _products) {
      if (!uniqueCategories.contains(product.category)) {
        uniqueCategories.add(product.category);
      }
    }

    return uniqueCategories;
  }

  Future<void> loadProducts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final loadedProducts = await _bookApiService.fetchBooks();

      if (loadedProducts.isNotEmpty) {
        _products = loadedProducts;
      }

      _errorMessage = null;
    } catch (_) {
      _products = List<Product>.from(_fallbackProducts);
      _errorMessage = 'تعذر تحميل الكتب من الإنترنت، وتم عرض كتب احتياطية.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshProducts() async {
    await loadProducts();
  }

  List<Product> getProductsByCategory(String category) {
    return _products.where((product) => product.category == category).toList();
  }

  bool isInCart(String productId) {
    return _cartItems.any((item) => item.id == productId);
  }

  bool isFavorite(String productId) {
    return _favoriteItems.any((item) => item.id == productId);
  }

  void addToCart(Product product) {
    final exists = _cartItems.any((item) => item.id == product.id);

    if (!exists) {
      _cartItems.add(product);
      notifyListeners();
    }
  }

  void removeFromCart(String productId) {
    _cartItems.removeWhere((item) => item.id == productId);
    notifyListeners();
  }

  void toggleFavorite(Product product) {
    final index = _favoriteItems.indexWhere((item) => item.id == product.id);

    if (index >= 0) {
      _favoriteItems.removeAt(index);
    } else {
      _favoriteItems.add(product);
    }

    notifyListeners();
  }

  static const List<Product> _fallbackProducts = [
    Product(
      id: 'b1',
      name: 'رياض الصالحين',
      author: 'الإمام النووي',
      description:
          'كتاب ديني مشهور يجمع أبوابًا مهمة من الأخلاق والعبادات والآداب الإسلامية.',
      price: 45.0,
      imagePath: 'https://placehold.co/300x450/png?text=Riyad+AlSalihin',
      category: 'كتب دينية',
    ),
    Product(
      id: 'b2',
      name: 'الأربعون النووية',
      author: 'الإمام النووي',
      description:
          'مجموعة مختارة من الأحاديث النبوية الجامعة لأصول عظيمة في الدين.',
      price: 25.0,
      imagePath: 'https://placehold.co/300x450/png?text=AlNawawi+40',
      category: 'كتب دينية',
    ),
    Product(
      id: 'b3',
      name: 'فقه العبادات',
      author: 'د. عبد الله الحكمي',
      description:
          'كتاب يشرح أساسيات الطهارة والصلاة والصيام والزكاة والحج بلغة واضحة وميسرة.',
      price: 38.0,
      imagePath: 'https://placehold.co/300x450/png?text=Fiqh+AlEbadat',
      category: 'كتب دينية',
    ),
    Product(
      id: 'b4',
      name: 'مدخل إلى الفلسفة',
      author: 'د. سامي العمري',
      description:
          'كتاب تمهيدي يعرّف القارئ بالمفاهيم الفلسفية الأساسية وأهم المدارس الفكرية.',
      price: 55.0,
      imagePath: 'https://placehold.co/300x450/png?text=Intro+Philosophy',
      category: 'كتب فلسفية',
    ),
    Product(
      id: 'b5',
      name: 'الفلسفة والمنطق',
      author: 'د. نادر القحطاني',
      description:
          'كتاب يوضح العلاقة بين التفكير المنطقي والبحث الفلسفي وبناء الحجج وتحليل الأفكار.',
      price: 42.0,
      imagePath: 'https://placehold.co/300x450/png?text=Philosophy+Logic',
      category: 'كتب فلسفية',
    ),
    Product(
      id: 'b6',
      name: 'تاريخ الفكر الفلسفي',
      author: 'د. مازن الشريف',
      description:
          'يعرض تطور الفكر الفلسفي عبر العصور وأبرز الفلاسفة والمدارس الفلسفية.',
      price: 60.0,
      imagePath: 'https://placehold.co/300x450/png?text=History+of+Philosophy',
      category: 'كتب فلسفية',
    ),
    Product(
      id: 'b7',
      name: 'مقدمة في الفيزياء',
      author: 'د. أحمد سالم',
      description:
          'مدخل مبسط إلى مفاهيم الحركة والطاقة والقوى والقوانين الفيزيائية الأساسية.',
      price: 70.0,
      imagePath: 'https://placehold.co/300x450/png?text=Physics+Intro',
      category: 'كتب علمية',
    ),
    Product(
      id: 'b8',
      name: 'أساسيات علم الأحياء',
      author: 'د. سمير خالد',
      description:
          'كتاب يشرح الخلية والوراثة والكائنات الحية والعمليات الحيوية بشكل منظم ومبسط.',
      price: 68.0,
      imagePath: 'https://placehold.co/300x450/png?text=Biology+Basics',
      category: 'كتب علمية',
    ),
    Product(
      id: 'b9',
      name: 'عجائب الكون',
      author: 'د. نادر يوسف',
      description:
          'كتاب علمي مشوق حول الفضاء والنجوم والمجرات وتكوين الكون بأسلوب سهل.',
      price: 75.0,
      imagePath: 'https://placehold.co/300x450/png?text=Universe+Wonders',
      category: 'كتب علمية',
    ),
    Product(
      id: 'b10',
      name: 'الأدب العربي القديم',
      author: 'د. فهد العتيبي',
      description:
          'كتاب يستعرض مراحل الأدب العربي القديم ونماذج من الشعر والنثر العربي.',
      price: 50.0,
      imagePath: 'https://placehold.co/300x450/png?text=Arabic+Literature',
      category: 'كتب أدبية',
    ),
    Product(
      id: 'b11',
      name: 'فن الكتابة والتعبير',
      author: 'أ. خالد السبيعي',
      description:
          'كتاب يساعد على تطوير مهارات الكتابة وصياغة الأفكار والتعبير بأسلوب منظم.',
      price: 36.0,
      imagePath: 'https://placehold.co/300x450/png?text=Writing+Skills',
      category: 'كتب أدبية',
    ),
    Product(
      id: 'b12',
      name: 'تاريخ الحضارات',
      author: 'د. ياسر الحربي',
      description:
          'كتاب يقدم نظرة شاملة حول نشأة الحضارات الإنسانية وتطورها عبر التاريخ.',
      price: 58.0,
      imagePath:
          'https://placehold.co/300x450/png?text=History+of+Civilizations',
      category: 'كتب تاريخية',
    ),
  ];
}