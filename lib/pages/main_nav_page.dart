import 'package:flutter/material.dart';

import '../models/order.dart';
import '../models/product.dart';
import 'account_page.dart';
import 'cart_page.dart';
import 'history_page.dart';
import 'home_page.dart';

class MainNavPage extends StatefulWidget {
  const MainNavPage({super.key});

  @override
  State<MainNavPage> createState() => _MainNavPageState();
}

class _MainNavPageState extends State<MainNavPage> {
  final List<Product> _cart = [];
  final List<Order> _orders = [];
  int _selectedIndex = 0;

  void _addToCart(Product product) {
    setState(() {
      _cart.add(product);
    });
  }

  void _clearCart() {
    setState(() {
      _cart.clear();
    });
  }

  void _saveOrder(Order order) {
    setState(() {
      _orders.insert(0, order);
      _cart.clear();
      _selectedIndex = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(cartCount: _cart.length, onAddToCart: _addToCart),
      CartPage(
        cart: _cart,
        onClearCart: _clearCart,
        onCheckoutSuccess: _saveOrder,
      ),
      HistoryPage(orders: _orders),
      const AccountPage(),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        selectedItemColor: const Color(0xFF6D4C41),
        unselectedItemColor: Colors.grey,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.coffee),
            label: 'Menu',
          ),
          BottomNavigationBarItem(
            icon: Badge.count(
              count: _cart.length,
              isLabelVisible: _cart.isNotEmpty,
              child: const Icon(Icons.shopping_cart),
            ),
            label: 'Cart',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'Riwayat',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Akun',
          ),
        ],
      ),
    );
  }
}
