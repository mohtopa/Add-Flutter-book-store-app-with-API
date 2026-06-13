import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/shop_provider.dart';
import '../widgets/count_badge_icon.dart';
import 'cart_screen.dart';
import 'favorites_screen.dart';

class ProductDetailsScreen extends StatelessWidget {
  final Product product;

  const ProductDetailsScreen({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    final ShopProvider shop = context.watch<ShopProvider>();
    final bool isFavorite = shop.isFavorite(product.id);
    final bool isInCart = shop.isInCart(product.id);

    return Scaffold(
      backgroundColor: const Color(0xFFEFF7FF),
      appBar: AppBar(
        title: const Text(
          'تفاصيل الكتاب',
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
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bool isWide = constraints.maxWidth >= 850;

            return ListView(
              padding: const EdgeInsets.all(18),
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF6ED6D9),
                        Color(0xFF0B66F6),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.14),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.auto_stories_rounded,
                        color: Colors.white,
                        size: 36,
                      ),
                      SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          'معلومات الكتاب',
                          textAlign: TextAlign.start,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                if (isWide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 4,
                        child: _ImageBox(product: product),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        flex: 6,
                        child: _InfoBox(
                          product: product,
                          isFavorite: isFavorite,
                          isInCart: isInCart,
                        ),
                      ),
                    ],
                  )
                else ...[
                  _ImageBox(product: product),
                  const SizedBox(height: 18),
                  _InfoBox(
                    product: product,
                    isFavorite: isFavorite,
                    isInCart: isInCart,
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ImageBox extends StatelessWidget {
  final Product product;

  const _ImageBox({
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 430,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Center(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Image.network(
            product.imagePath,
            height: 390,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) {
              return Container(
                height: 390,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(
                  Icons.menu_book_rounded,
                  color: Colors.grey.shade500,
                  size: 80,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  final Product product;
  final bool isFavorite;
  final bool isInCart;

  const _InfoBox({
    required this.product,
    required this.isFavorite,
    required this.isInCart,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ShopProvider>(
      builder: (context, shop, _) {
        return Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product.name,
                textAlign: TextAlign.start,
                style: const TextStyle(
                  fontSize: 28,
                  height: 1.25,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF172033),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'المؤلف: ${product.author}',
                textAlign: TextAlign.start,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.blueGrey.shade600,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _InfoChip(
                    icon: Icons.category_outlined,
                    text: product.category,
                  ),
                  _InfoChip(
                    icon: Icons.payments_outlined,
                    text: '${product.price.toStringAsFixed(0)} ر.س',
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text(
                'وصف الكتاب',
                textAlign: TextAlign.start,
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF172033),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                product.description,
                textAlign: TextAlign.start,
                style: TextStyle(
                  fontSize: 16,
                  height: 1.8,
                  color: Colors.blueGrey.shade800,
                ),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0B66F6),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () {
                    final bool alreadyInCart =
                        context.read<ShopProvider>().isInCart(product.id);

                    if (alreadyInCart) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('الكتاب موجود بالفعل في السلة'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                      return;
                    }

                    context.read<ShopProvider>().addToCart(product);

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('تمت إضافة الكتاب إلى السلة'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                  icon: Icon(
                    isInCart
                        ? Icons.check_circle_outline
                        : Icons.shopping_cart_outlined,
                  ),
                  label: Text(
                    isInCart ? 'موجود في السلة' : 'إضافة إلى السلة',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor:
                        isFavorite ? Colors.red : const Color(0xFF0B66F6),
                    side: BorderSide(
                      color:
                          isFavorite ? Colors.red : const Color(0xFF0B66F6),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () {
                    final bool wasFavorite =
                        context.read<ShopProvider>().isFavorite(product.id);

                    context.read<ShopProvider>().toggleFavorite(product);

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
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                  ),
                  label: Text(
                    isFavorite ? 'إزالة من المفضلة' : 'إضافة إلى المفضلة',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoChip({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF3FF),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 19,
            color: const Color(0xFF0B66F6),
          ),
          const SizedBox(width: 7),
          Text(
            text,
            style: const TextStyle(
              color: Color(0xFF0B66F6),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}