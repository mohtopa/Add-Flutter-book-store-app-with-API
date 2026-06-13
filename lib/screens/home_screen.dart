import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/shop_provider.dart';
import '../widgets/count_badge_icon.dart';
import 'cart_screen.dart';
import 'categories_screen.dart';
import 'category_books_screen.dart';
import 'favorites_screen.dart';
import 'product_details_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    final categories = _cleanCategories(shop.products);

    return Scaffold(
      backgroundColor: const Color(0xFFEFF7FF),
      appBar: AppBar(
        title: const Text(
          'متجر الكتب',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          CountBadgeIcon(
            icon: Icons.favorite_border,
            count: shop.favoriteCount,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const FavoritesScreen(),
                ),
              );
            },
          ),
          CountBadgeIcon(
            icon: Icons.shopping_cart_outlined,
            count: shop.cartCount,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const CartScreen(),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'تحديث الكتب',
            onPressed: shop.isLoading
                ? null
                : () {
                    context.read<ShopProvider>().refreshProducts();
                  },
            icon: const Icon(Icons.refresh),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: shop.isLoading && shop.products.isEmpty
          ? const _LoadingView()
          : RefreshIndicator(
              onRefresh: () {
                return context.read<ShopProvider>().refreshProducts();
              },
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final double maxContentWidth =
                      constraints.maxWidth >= 1300
                          ? 1250.0
                          : constraints.maxWidth;

                  return Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: maxContentWidth,
                      ),
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
                        children: [
                          if (shop.errorMessage != null)
                            _MessageBox(message: shop.errorMessage!),

                          const _HeroSection(),

                          const SizedBox(height: 26),

                          _SectionHeader(
                            title: 'الأقسام',
                            actionText: 'عرض الكل',
                            onActionTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const CategoriesScreen(),
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 14),

                          _CategoriesRow(categories: categories),

                          const SizedBox(height: 30),

                          for (final category in categories) ...[
                            _BooksSection(
                              title: category,
                              books: _booksByCategory(
                                shop.products,
                                category,
                              ),
                            ),
                            const SizedBox(height: 30),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }

  static List<String> _cleanCategories(List<Product> products) {
    final List<String> categories = [];

    for (final product in products) {
      final String category = product.category.trim();

      if (category.isNotEmpty && !categories.contains(category)) {
        categories.add(category);
      }
    }

    return categories;
  }

  static List<Product> _booksByCategory(
    List<Product> products,
    String category,
  ) {
    return products
        .where((product) => product.category.trim() == category.trim())
        .take(4)
        .toList();
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 14),
          Text('جاري تحميل الكتب...'),
        ],
      ),
    );
  }
}

class _MessageBox extends StatelessWidget {
  final String message;

  const _MessageBox({
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.orange.shade200),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline,
            color: Colors.orange,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              textAlign: TextAlign.start,
              style: const TextStyle(height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF65D6D8),
            Color(0xFF0B66F6),
          ],
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.14),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: const Row(
        children: [
          Icon(
            Icons.local_library_rounded,
            color: Colors.white,
            size: 48,
          ),
          SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'مرحبًا بك في متجر الكتب',
                  textAlign: TextAlign.start,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'استعرض الكتب حسب الأقسام، ثم أضف ما تريد إلى السلة أو المفضلة.',
                  textAlign: TextAlign.start,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? actionText;
  final VoidCallback? onActionTap;

  const _SectionHeader({
    required this.title,
    this.actionText,
    this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.start,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF172033),
            ),
          ),
        ),
        if (actionText != null && onActionTap != null)
          TextButton(
            onPressed: onActionTap,
            child: Text(
              actionText!,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
      ],
    );
  }
}

class _CategoriesRow extends StatelessWidget {
  final List<String> categories;

  const _CategoriesRow({
    required this.categories,
  });

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) {
      return const SizedBox(
        height: 100,
        child: Center(
          child: Text('لا توجد أقسام حاليًا'),
        ),
      );
    }

    return SizedBox(
      height: 125,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          final String category = categories[index];

          return _CategoryCard(
            category: category,
            icon: _iconForCategory(category),
          );
        },
      ),
    );
  }

  IconData _iconForCategory(String category) {
    if (category.contains('دينية')) {
      return Icons.menu_book_rounded;
    }

    if (category.contains('فلسفية')) {
      return Icons.psychology_alt_rounded;
    }

    if (category.contains('علمية')) {
      return Icons.science_rounded;
    }

    if (category.contains('أدبية')) {
      return Icons.edit_note_rounded;
    }

    if (category.contains('تاريخية')) {
      return Icons.account_balance_rounded;
    }

    return Icons.local_library_rounded;
  }
}

class _CategoryCard extends StatelessWidget {
  final String category;
  final IconData icon;

  const _CategoryCard({
    required this.category,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 172,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CategoryBooksScreen(category: category),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.045),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
            border: Border.all(
              color: const Color(0xFFDCEBFF),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: const Color(0xFF0B66F6),
                size: 36,
              ),
              const SizedBox(height: 12),
              Text(
                category,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF172033),
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BooksSection extends StatelessWidget {
  final String title;
  final List<Product> books;

  const _BooksSection({
    required this.title,
    required this.books,
  });

  @override
  Widget build(BuildContext context) {
    if (books.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        _SectionHeader(
          title: title,
          actionText: 'عرض الكل',
          onActionTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CategoryBooksScreen(category: title),
              ),
            );
          },
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 318,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: books.length,
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              final Product book = books[index];

              return _HomeBookCard(book: book);
            },
          ),
        ),
      ],
    );
  }
}

class _HomeBookCard extends StatelessWidget {
  final Product book;

  const _HomeBookCard({
    required this.book,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ShopProvider>(
      builder: (context, shop, _) {
        final bool isFavorite = shop.isFavorite(book.id);

        return SizedBox(
          width: 205,
          child: Card(
            elevation: 0,
            color: Colors.white,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProductDetailsScreen(product: book),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Image.network(
                            book.imagePath,
                            width: double.infinity,
                            height: 130,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) {
                              return Container(
                                width: double.infinity,
                                height: 130,
                                color: Colors.grey.shade200,
                                child: Icon(
                                  Icons.menu_book_rounded,
                                  color: Colors.grey.shade500,
                                  size: 45,
                                ),
                              );
                            },
                          ),
                        ),
                        Positioned(
                          top: 8,
                          left: 8,
                          child: InkWell(
                            onTap: () {
                              final bool wasFavorite = context
                                  .read<ShopProvider>()
                                  .isFavorite(book.id);

                              context
                                  .read<ShopProvider>()
                                  .toggleFavorite(book);

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    wasFavorite
                                        ? 'تمت إزالة الكتاب من المفضلة'
                                        : 'تمت إضافة الكتاب إلى المفضلة',
                                  ),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(30),
                            child: Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.94),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                isFavorite
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: isFavorite ? Colors.red : Colors.black87,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      book.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.start,
                      style: const TextStyle(
                        fontSize: 15.5,
                        height: 1.25,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF172033),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      book.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.start,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.blueGrey.shade600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${book.price.toStringAsFixed(0)} ر.س',
                      textAlign: TextAlign.start,
                      style: const TextStyle(
                        color: Color(0xFF0B66F6),
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    SizedBox(
                      width: double.infinity,
                      height: 40,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0B66F6),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  ProductDetailsScreen(product: book),
                            ),
                          );
                        },
                        child: const Text(
                          'التفاصيل',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}