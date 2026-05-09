import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/account.dart';

class AccountService {
  static const String _accountsKey = 'accounts';
  static const String _currentUserKey = 'current_user';

  Future<List<Account>> loadAccounts() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_accountsKey);

    if (saved == null) {
      final demoAccounts = _demoAccounts;
      await saveAccounts(demoAccounts);
      return demoAccounts;
    }

    final List<dynamic> data = jsonDecode(saved) as List<dynamic>;
    return data
        .map((item) => Account.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Account?> loadCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_currentUserKey);

    if (saved == null) return null;

    return Account.fromJson(jsonDecode(saved) as Map<String, dynamic>);
  }

  Future<void> saveAccounts(List<Account> accounts) async {
    final prefs = await SharedPreferences.getInstance();
    final data = accounts.map((account) => account.toJson()).toList();

    await prefs.setString(_accountsKey, jsonEncode(data));
  }

  Future<void> saveCurrentUser(Account? account) async {
    final prefs = await SharedPreferences.getInstance();

    if (account == null) {
      await prefs.remove(_currentUserKey);
      return;
    }

    await prefs.setString(_currentUserKey, jsonEncode(account.toJson()));
  }

  List<Account> get _demoAccounts {
    return const [
      Account(
        username: 'Andriyan',
        email: 'andriyan@mail.com',
        password: '123456',
      ),
      Account(
        username: 'Coffee Lover',
        email: 'coffee@mail.com',
        password: '123456',
      ),
      Account(
        username: 'User Demo',
        email: 'demo@mail.com',
        password: '123456',
      ),
    ];
  }
}
