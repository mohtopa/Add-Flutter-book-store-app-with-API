class Product {
  final String id;
  final String name;
  final String author;
  final String description;
  final double price;
  final String imagePath;
  final String category;

  const Product({
    required this.id,
    required this.name,
    required this.author,
    required this.description,
    required this.price,
    required this.imagePath,
    required this.category,
  });

  factory Product.fromOpenLibrary(
    Map<String, dynamic> json, {
    required String category,
  }) {
    final String key = _cleanText(json['key']?.toString()) ?? '';
    final String title =
        _cleanText(json['title']?.toString()) ?? 'كتاب بدون عنوان';

    final List<String> authors = _extractStringList(json['author_name']);
    final List<String> subjects = _extractStringList(json['subject']);
    final int? coverId = (json['cover_i'] as num?)?.toInt();

    final String description = subjects.isEmpty
        ? 'كتاب إلكتروني متاح ضمن مكتبة رقمية عامة.'
        : 'موضوعات الكتاب: ${subjects.take(3).join('، ')}.';

    final String imageUrl = coverId == null
        ? 'https://placehold.co/300x450/png?text=Book+Cover'
        : 'https://covers.openlibrary.org/b/id/$coverId-M.jpg';

    return Product(
      id: key.isEmpty ? '$category-${title.hashCode}' : key,
      name: title,
      author: authors.isEmpty ? 'مؤلف غير معروف' : authors.join('، '),
      description: description,
      price: _generatePrice(title.hashCode.abs()),
      imagePath: imageUrl,
      category: category,
    );
  }

  static String? _cleanText(String? value) {
    final String? text = value?.trim();

    if (text == null || text.isEmpty) {
      return null;
    }

    return text;
  }

  static List<String> _extractStringList(dynamic value) {
    if (value is! List) {
      return const [];
    }

    return value
        .map((item) => _cleanText(item.toString()))
        .whereType<String>()
        .toList();
  }

  static double _generatePrice(int seed) {
    final int price = 25 + (seed % 70);
    return price.toDouble();
  }
}