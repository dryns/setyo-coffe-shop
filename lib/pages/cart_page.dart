import 'package:flutter/material.dart';

import '../models/order.dart';
import '../models/product.dart';
import '../widgets/coffee_background.dart';
import '../widgets/cart_item_tile.dart';
import 'checkout_page.dart';

class CartPage extends StatelessWidget {
  final List<Product> cart;
  final bool isLoggedIn;
  final String? currentUsername;
  final VoidCallback onRequireLogin;
  final ValueChanged<Product> onDecreaseItem;
  final ValueChanged<Product> onIncreaseItem;
  final VoidCallback onClearCart;
  final ValueChanged<Order> onCheckoutSuccess;

  const CartPage({
    super.key,
    required this.cart,
    required this.isLoggedIn,
    required this.currentUsername,
    required this.onRequireLogin,
    required this.onDecreaseItem,
    required this.onIncreaseItem,
    required this.onClearCart,
    required this.onCheckoutSuccess,
  });

  Map<int, _CartEntry> get _groupedCart {
    final Map<int, _CartEntry> items = {};

    for (final product in cart) {
      final current = items[product.id];
      items[product.id] = _CartEntry(
        product: product,
        quantity: (current?.quantity ?? 0) + 1,
      );
    }

    return items;
  }

  int get totalPrice {
    return cart.fold(0, (total, product) => total + product.price);
  }

  @override
  Widget build(BuildContext context) {
    final items = _groupedCart.values.toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E1),
      appBar: AppBar(title: const Text('Keranjang')),
      body: CoffeeBackground(
        child: cart.isEmpty
            ? const Center(child: Text('Keranjang masih kosong'))
            : Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.only(top: 12),
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];

                        return CartItemTile(
                          product: item.product,
                          quantity: item.quantity,
                          onDecrease: () => onDecreaseItem(item.product),
                          onIncrease: () => onIncreaseItem(item.product),
                        );
                      },
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(16),
                    color: Colors.white,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Rp $totalPrice',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF4E342E),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        ElevatedButton.icon(
                          onPressed: () {
                            if (!isLoggedIn) {
                              onRequireLogin();
                              return;
                            }

                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => CheckoutPage(
                                  cart: List<Product>.from(cart),
                                  buyerName: currentUsername ?? '',
                                  onCheckoutSuccess: onCheckoutSuccess,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.receipt_long),
                          label: const Text('Checkout'),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: () {
                            onClearCart();
                          },
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('Clear Cart'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _CartEntry {
  final Product product;
  final int quantity;

  const _CartEntry({required this.product, required this.quantity});
}
