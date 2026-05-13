import 'package:flutter/material.dart';

import '../models/account.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../services/account_service.dart';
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
  final AccountService _accountService = AccountService();
  final List<Product> _cart = [];
  final List<Order> _orders = [];
  final List<Product> _favoriteProducts = [];
  List<Account> _accounts = [];
  Account? _currentUser;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadAccountData();
  }

  Future<void> _loadAccountData() async {
    final accounts = await _accountService.loadAccounts();
    final currentUser = await _accountService.loadCurrentUser();

    if (!mounted) return;

    setState(() {
      _accounts = accounts;
      _currentUser = currentUser;
    });
  }

  void _addToCart(Product product) {
    setState(() {
      _cart.add(product);
    });
  }

  void _toggleFavorite(Product product) {
    if (_currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan login terlebih dahulu')),
      );
      setState(() {
        _selectedIndex = 3;
      });
      return;
    }

    setState(() {
      final exists = _favoriteProducts.any((item) => item.id == product.id);
      if (exists) {
        _favoriteProducts.removeWhere((item) => item.id == product.id);
      } else {
        _favoriteProducts.add(product);
      }
    });
  }

  void _decreaseCart(Product product) {
    final index = _cart.indexWhere((item) => item.id == product.id);
    if (index == -1) return;

    setState(() {
      _cart.removeAt(index);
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

  Future<void> _registerAccount(Account account) async {
    setState(() {
      _accounts.add(account);
    });
    await _accountService.saveAccounts(_accounts);
  }

  Future<void> _loginAccount(Account account) async {
    setState(() {
      _currentUser = account;
    });
    await _accountService.saveCurrentUser(account);
  }

  Future<void> _logoutAccount() async {
    setState(() {
      _currentUser = null;
    });
    await _accountService.saveCurrentUser(null);
  }

  Future<void> _updateAccount(Account updatedAccount) async {
    final index = _accounts.indexWhere(
      (account) => account.email == _currentUser?.email,
    );

    setState(() {
      if (index != -1) {
        _accounts[index] = updatedAccount;
      }
      _currentUser = updatedAccount;
    });

    await _accountService.saveAccounts(_accounts);
    await _accountService.saveCurrentUser(updatedAccount);
  }

  void _openAccountLogin() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Silakan login terlebih dahulu')),
    );

    setState(() {
      _selectedIndex = 3;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(
        onAddToCart: _addToCart,
        onToggleFavorite: _toggleFavorite,
        favoriteProductIds: _favoriteProducts.map((item) => item.id).toList(),
      ),
      CartPage(
        cart: _cart,
        isLoggedIn: _currentUser != null,
        currentUsername: _currentUser?.username,
        onRequireLogin: _openAccountLogin,
        onDecreaseItem: _decreaseCart,
        onIncreaseItem: _addToCart,
        onClearCart: _clearCart,
        onCheckoutSuccess: _saveOrder,
      ),
      HistoryPage(orders: _orders),
      AccountPage(
        accounts: _accounts,
        currentUser: _currentUser,
        onRegister: _registerAccount,
        onLogin: _loginAccount,
        onLogout: _logoutAccount,
        onUpdateProfile: _updateAccount,
        orders: _orders,
        favoriteProducts: _favoriteProducts,
      ),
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
