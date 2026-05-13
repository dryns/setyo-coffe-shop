import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/account.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../widgets/coffee_background.dart';

class AccountPage extends StatefulWidget {
  final List<Account> accounts;
  final Account? currentUser;
  final List<Order> orders;
  final List<Product> favoriteProducts;
  final ValueChanged<Account> onRegister;
  final ValueChanged<Account> onLogin;
  final ValueChanged<Account> onUpdateProfile;
  final VoidCallback onLogout;

  const AccountPage({
    super.key,
    required this.accounts,
    required this.currentUser,
    required this.orders,
    required this.favoriteProducts,
    required this.onRegister,
    required this.onLogin,
    required this.onUpdateProfile,
    required this.onLogout,
  });

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isRegisterMode = false;

  void _login() {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final matches = widget.accounts.where(
      (account) => account.email == email && account.password == password,
    );

    if (matches.isEmpty) {
      _showMessage('Email atau password salah');
      return;
    }

    widget.onLogin(matches.first);
    _clearFields();
    _showMessage('Berhasil login');
  }

  void _register() {
    final username = _usernameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (username.isEmpty || email.isEmpty || password.isEmpty) {
      _showMessage('Username, email, dan password wajib diisi');
      return;
    }

    final account = Account(
      username: username,
      email: email,
      password: password,
    );

    widget.onRegister(account);
    setState(() => _isRegisterMode = false);
    _clearFields();
    _showMessage('Akun berhasil dibuat');
  }

  Future<void> _pickEmailAccount() async {
    if (_isRegisterMode || widget.accounts.isEmpty) return;

    final selected = await showModalBottomSheet<Account>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _AccountPickerSheet(accounts: widget.accounts),
    );

    if (selected == null) return;

    _emailController.text = selected.email;
    _passwordController.text = selected.password;
  }

  void _clearFields() {
    _usernameController.clear();
    _emailController.clear();
    _passwordController.clear();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = widget.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF4),
      appBar: AppBar(title: const Text('Account')),
      body: CoffeeBackground(
        child: currentUser == null
            ? _BeforeLoginView(
                isRegisterMode: _isRegisterMode,
                usernameController: _usernameController,
                emailController: _emailController,
                passwordController: _passwordController,
                onLogin: _login,
                onRegister: _register,
                onPickEmail: _pickEmailAccount,
                onToggleMode: () {
                  setState(() {
                    _isRegisterMode = !_isRegisterMode;
                    _clearFields();
                  });
                },
              )
            : _AfterLoginView(
                account: currentUser,
                orders: widget.orders,
                favoriteProducts: widget.favoriteProducts,
                onLogout: widget.onLogout,
                onUpdateProfile: widget.onUpdateProfile,
              ),
      ),
    );
  }
}

class _BeforeLoginView extends StatelessWidget {
  final bool isRegisterMode;
  final TextEditingController usernameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final VoidCallback onLogin;
  final VoidCallback onRegister;
  final VoidCallback onPickEmail;
  final VoidCallback onToggleMode;

  const _BeforeLoginView({
    required this.isRegisterMode,
    required this.usernameController,
    required this.emailController,
    required this.passwordController,
    required this.onLogin,
    required this.onRegister,
    required this.onPickEmail,
    required this.onToggleMode,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 12),
          const CircleAvatar(
            radius: 48,
            backgroundColor: Color(0xFFE9D8C4),
            child: Icon(Icons.person, size: 56, color: Color(0xFF6D4C41)),
          ),
          const SizedBox(height: 18),
          const Text(
            'Welcome to Setyo Coffee Shop',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w800,
              color: Color(0xFF2F1B12),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Login to continue',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF9A7563)),
          ),
          const SizedBox(height: 24),
          _AuthCard(
            isRegisterMode: isRegisterMode,
            usernameController: usernameController,
            emailController: emailController,
            passwordController: passwordController,
            onLogin: onLogin,
            onRegister: onRegister,
            onPickEmail: onPickEmail,
            onToggleMode: onToggleMode,
          ),
          const SizedBox(height: 24),
          const _ApplicationInfo(),
        ],
      ),
    );
  }
}

class _AuthCard extends StatelessWidget {
  final bool isRegisterMode;
  final TextEditingController usernameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final VoidCallback onLogin;
  final VoidCallback onRegister;
  final VoidCallback onPickEmail;
  final VoidCallback onToggleMode;

  const _AuthCard({
    required this.isRegisterMode,
    required this.usernameController,
    required this.emailController,
    required this.passwordController,
    required this.onLogin,
    required this.onRegister,
    required this.onPickEmail,
    required this.onToggleMode,
  });

  @override
  Widget build(BuildContext context) {
    return _SoftPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isRegisterMode)
            TextField(
              controller: usernameController,
              decoration: const InputDecoration(
                labelText: 'Username',
                prefixIcon: Icon(Icons.badge_outlined),
              ),
            ),
          if (isRegisterMode) const SizedBox(height: 12),
          TextField(
            controller: emailController,
            onTap: onPickEmail,
            readOnly: false,
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.email_outlined),
            ),
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: passwordController,
            decoration: const InputDecoration(
              labelText: 'Password',
              prefixIcon: Icon(Icons.lock_outline),
            ),
            obscureText: true,
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: isRegisterMode ? onRegister : onLogin,
            icon: Icon(isRegisterMode ? Icons.person_add : Icons.login),
            label: Text(isRegisterMode ? 'Daftar' : 'Login'),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: onToggleMode,
            child: Text(
              isRegisterMode
                  ? 'Sudah punya akun? Login'
                  : 'Belum punya akun? Daftar',
            ),
          ),
        ],
      ),
    );
  }
}

class _AfterLoginView extends StatelessWidget {
  final Account account;
  final List<Order> orders;
  final List<Product> favoriteProducts;
  final ValueChanged<Account> onUpdateProfile;
  final VoidCallback onLogout;

  const _AfterLoginView({
    required this.account,
    required this.orders,
    required this.favoriteProducts,
    required this.onUpdateProfile,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 18),
          _ProfileAvatar(account: account, radius: 56),
          const SizedBox(height: 16),
          Text(
            account.username,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Color(0xFF2F1B12),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            account.email,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF9A7563)),
          ),
          const SizedBox(height: 8),
          const Text(
            'Coffee Lover',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF6D4C41),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 28),
          _ProfileMenuTile(
            icon: Icons.person_outline,
            title: 'My Account',
            onTap: () => _showMyAccount(context),
          ),
          _ProfileMenuTile(
            icon: Icons.receipt_long_outlined,
            title: 'My Orders',
            onTap: () => _showMyOrders(context),
          ),
          _ProfileMenuTile(
            icon: Icons.favorite_border,
            title: 'Favorite Menu',
            onTap: () => _showFavorites(context),
          ),
          _ProfileMenuTile(
            icon: Icons.edit_outlined,
            title: 'Edit Profile',
            onTap: () => _showEditProfile(context),
          ),
          _ProfileMenuTile(
            icon: Icons.logout,
            title: 'Logout',
            onTap: onLogout,
            isLogout: true,
          ),
          const SizedBox(height: 18),
          const _ApplicationInfo(),
        ],
      ),
    );
  }

  void _showMyAccount(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _InfoSheet(
        title: 'My Account',
        children: [
          _ProfileAvatar(account: account, radius: 38),
          const SizedBox(height: 12),
          Text('Username: ${account.username}'),
          Text('Email: ${account.email}'),
          const Text('Status: Coffee Lover'),
        ],
      ),
    );
  }

  void _showMyOrders(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _InfoSheet(
        title: 'My Orders',
        children: orders.isEmpty
            ? [const Text('Belum ada riwayat checkout')]
            : orders
                  .map(
                    (order) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(order.buyerName),
                      subtitle: Text('${order.items.length} item pesanan'),
                      trailing: Text('Rp ${order.total}'),
                    ),
                  )
                  .toList(),
      ),
    );
  }

  void _showFavorites(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _InfoSheet(
        title: 'Favorite Menu',
        children: favoriteProducts.isEmpty
            ? [const Text('Belum ada menu favorit')]
            : favoriteProducts
                  .map(
                    (product) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset(
                          product.image,
                          width: 48,
                          height: 48,
                          fit: BoxFit.cover,
                        ),
                      ),
                      title: Text(product.name),
                      subtitle: Text(product.category),
                      trailing: Text('Rp ${product.price}'),
                    ),
                  )
                  .toList(),
      ),
    );
  }

  void _showEditProfile(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) =>
          _EditProfileSheet(account: account, onSave: onUpdateProfile),
    );
  }
}

class _EditProfileSheet extends StatefulWidget {
  final Account account;
  final ValueChanged<Account> onSave;

  const _EditProfileSheet({required this.account, required this.onSave});

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  late final TextEditingController _usernameController;
  late final TextEditingController _emailController;
  String? _imagePath;

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController(text: widget.account.username);
    _emailController = TextEditingController(text: widget.account.email);
    _imagePath = widget.account.imagePath;
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);

    if (image == null) return;

    setState(() {
      _imagePath = image.path;
    });
  }

  void _save() {
    widget.onSave(
      widget.account.copyWith(
        username: _usernameController.text.trim(),
        email: _emailController.text.trim(),
        imagePath: _imagePath,
      ),
    );
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _SheetContainer(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Edit Profile',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
            Center(
              child: GestureDetector(
                onTap: _pickImage,
                child: _ProfileAvatar(
                  account: widget.account.copyWith(imagePath: _imagePath),
                  radius: 48,
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _usernameController,
              decoration: const InputDecoration(
                labelText: 'Username',
                prefixIcon: Icon(Icons.badge_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Save Profile'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  final Account account;
  final double radius;

  const _ProfileAvatar({required this.account, required this.radius});

  @override
  Widget build(BuildContext context) {
    final imagePath = account.imagePath;
    final hasImage = imagePath != null && File(imagePath).existsSync();

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6D4C41).withValues(alpha: 0.16),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: const Color(0xFFE9D8C4),
        backgroundImage: hasImage ? FileImage(File(imagePath)) : null,
        child: hasImage
            ? null
            : Icon(Icons.person, size: radius, color: const Color(0xFF6D4C41)),
      ),
    );
  }
}

class _AccountPickerSheet extends StatelessWidget {
  final List<Account> accounts;

  const _AccountPickerSheet({required this.accounts});

  @override
  Widget build(BuildContext context) {
    return _SheetContainer(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pilih Akun',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          ...accounts.map(
            (account) => _AccountListTile(
              account: account,
              onTap: () => Navigator.pop(context, account),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoSheet extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _InfoSheet({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return _SheetContainer(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }
}

class _AccountListTile extends StatelessWidget {
  final Account account;
  final VoidCallback onTap;

  const _AccountListTile({required this.account, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: _ProfileAvatar(account: account, radius: 20),
        title: Text(
          account.username,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(account.email),
        trailing: const Icon(Icons.chevron_right, color: Color(0xFF9A7563)),
      ),
    );
  }
}

class _ProfileMenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool isLogout;

  const _ProfileMenuTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.isLogout = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isLogout ? const Color(0xFFB85C38) : const Color(0xFF4E342E);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFF4E6D3),
          child: Icon(icon, color: color),
        ),
        title: Text(
          title,
          style: TextStyle(fontWeight: FontWeight.w700, color: color),
        ),
        trailing: const Icon(Icons.chevron_right, color: Color(0xFFB08A74)),
      ),
    );
  }
}

class _ApplicationInfo extends StatelessWidget {
  const _ApplicationInfo();

  @override
  Widget build(BuildContext context) {
    return const Text(
      'Created By:\nAndriyan Susetyo\n\nVersion:\nSetyo Coffee Shop v1.0',
      textAlign: TextAlign.center,
      style: TextStyle(color: Color(0xFF9A7563), height: 1.35),
    );
  }
}

class _SoftPanel extends StatelessWidget {
  final Widget child;

  const _SoftPanel({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6D4C41).withValues(alpha: 0.12),
            blurRadius: 22,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _SheetContainer extends StatelessWidget {
  final Widget child;

  const _SheetContainer({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBF4),
        borderRadius: BorderRadius.circular(28),
      ),
      child: child,
    );
  }
}
