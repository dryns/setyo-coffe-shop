import 'package:flutter/material.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final List<_Account> _accounts = [];
  _Account? _activeAccount;
  bool _isRegisterMode = true;

  void _register() {
    if (_nameController.text.trim().isEmpty ||
        _emailController.text.trim().isEmpty ||
        _passwordController.text.trim().isEmpty) {
      _showMessage('Nama, email, dan password wajib diisi');
      return;
    }

    final account = _Account(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    setState(() {
      _accounts.add(account);
      _activeAccount = account;
      _clearFields();
    });

    _showMessage('Akun berhasil dibuat');
  }

  void _login() {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    final matches = _accounts.where(
      (account) => account.email == email && account.password == password,
    );

    if (matches.isEmpty) {
      _showMessage('Email atau password salah');
      return;
    }

    setState(() {
      _activeAccount = matches.first;
      _clearFields();
    });

    _showMessage('Berhasil masuk');
  }

  void _logout() {
    setState(() {
      _activeAccount = null;
    });
  }

  void _clearFields() {
    _nameController.clear();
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
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E1),
      appBar: AppBar(
        title: const Row(
          children: [Icon(Icons.person), SizedBox(width: 8), Text('Akun')],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_activeAccount != null)
              Card(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Akun Aktif',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF4E342E),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('Nama: ${_activeAccount!.name}'),
                      Text('Email: ${_activeAccount!.email}'),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _logout,
                        icon: const Icon(Icons.logout),
                        label: const Text('Keluar'),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 12),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: true,
                  icon: Icon(Icons.person_add),
                  label: Text('Daftar'),
                ),
                ButtonSegment(
                  value: false,
                  icon: Icon(Icons.login),
                  label: Text('Masuk'),
                ),
              ],
              selected: {_isRegisterMode},
              onSelectionChanged: (selected) {
                setState(() {
                  _isRegisterMode = selected.first;
                  _clearFields();
                });
              },
            ),
            const SizedBox(height: 16),
            if (_isRegisterMode)
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Lengkap',
                  prefixIcon: Icon(Icons.badge),
                ),
              ),
            if (_isRegisterMode) const SizedBox(height: 12),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _passwordController,
              decoration: const InputDecoration(
                labelText: 'Password',
                prefixIcon: Icon(Icons.lock),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _isRegisterMode ? _register : _login,
              icon: Icon(_isRegisterMode ? Icons.person_add : Icons.login),
              label: Text(_isRegisterMode ? 'Daftar Akun Baru' : 'Masuk Akun'),
            ),
            const SizedBox(height: 24),
            const Text(
              'Daftar Akun',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF4E342E),
              ),
            ),
            const SizedBox(height: 8),
            if (_accounts.isEmpty)
              const Text('Belum ada akun tersimpan')
            else
              ..._accounts.map(
                (account) => Card(
                  color: Colors.white,
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFD7CCC8),
                      child: Icon(Icons.person, color: Color(0xFF4E342E)),
                    ),
                    title: Text(account.name),
                    subtitle: Text(account.email),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Account {
  final String name;
  final String email;
  final String password;

  const _Account({
    required this.name,
    required this.email,
    required this.password,
  });
}
