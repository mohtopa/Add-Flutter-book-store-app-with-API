import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/shop_provider.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    final cartItems = shop.cartItems;

    return Scaffold(
      appBar: AppBar(
        title: const Text('السلة'),
      ),
      body: cartItems.isEmpty
          ? const Center(
              child: Text(
                'السلة فارغة حاليًا',
                style: TextStyle(fontSize: 16),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: cartItems.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final book = cartItems[index];

                      return Card(
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(10),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              book.imagePath,
                              width: 55,
                              height: 55,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) {
                                return Container(
                                  width: 55,
                                  height: 55,
                                  color: Colors.grey.shade300,
                                  child: const Icon(Icons.menu_book),
                                );
                              },
                            ),
                          ),
                          title: Text(
                            book.name,
                            textAlign: TextAlign.start,
                          ),
                          subtitle: Text(
                            '${book.author}\n${book.price.toStringAsFixed(0)} ر.س',
                            textAlign: TextAlign.start,
                          ),
                          isThreeLine: true,
                          trailing: IconButton(
                            onPressed: () {
                              context.read<ShopProvider>().removeFromCart(book.id);
                            },
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    color: Colors.white,
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'الإجمالي',
                            textAlign: TextAlign.start,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Text(
                          '${shop.cartTotal.toStringAsFixed(0)} ر.س',
                          textAlign: TextAlign.start,
                          style: const TextStyle(
                            fontSize: 18,
                            color: Colors.indigo,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}