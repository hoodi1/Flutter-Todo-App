import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_app/models/user_account.dart';

class AuthException implements Exception {
  final String message;
  AuthException(this.message);
  @override
  String toString() => message;
}

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  static const _accountsKey = 'todo_app_accounts';
  static const _currentUserKey = 'todo_app_current_user';

  String _normalizeEmail(String email) => email.trim().toLowerCase();

  String _generateSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return base64Url.encode(bytes);
  }

  String _hash(String input, String salt) =>
      sha256.convert(utf8.encode(salt + input)).toString();

  Future<Map<String, UserAccount>> _loadAccounts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_accountsKey);
    if (raw == null) return {};
    final Map<String, dynamic> decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map(
      (key, value) => MapEntry(key, UserAccount.fromJson(value as Map<String, dynamic>)),
    );
  }

  Future<void> _saveAccounts(Map<String, UserAccount> accounts) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(accounts.map((key, value) => MapEntry(key, value.toJson())));
    await prefs.setString(_accountsKey, encoded);
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String confirmPassword,
    required String securityQuestion,
    required String securityAnswer,
  }) async {
    final normalizedEmail = _normalizeEmail(email);
    if (password != confirmPassword) {
      throw AuthException('Passwords do not match.');
    }
    if (password.length < 6) {
      throw AuthException('Password must be at least 6 characters.');
    }

    final accounts = await _loadAccounts();
    if (accounts.containsKey(normalizedEmail)) {
      throw AuthException('An account with this email already exists.');
    }

    final passwordSalt = _generateSalt();
    final answerSalt = _generateSalt();
    accounts[normalizedEmail] = UserAccount(
      email: normalizedEmail,
      passwordHash: _hash(password, passwordSalt),
      passwordSalt: passwordSalt,
      securityQuestion: securityQuestion,
      securityAnswerHash: _hash(_normalizeAnswer(securityAnswer), answerSalt),
      securityAnswerSalt: answerSalt,
    );
    await _saveAccounts(accounts);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentUserKey, normalizedEmail);
  }

  Future<void> logIn({required String email, required String password}) async {
    final normalizedEmail = _normalizeEmail(email);
    final accounts = await _loadAccounts();
    final account = accounts[normalizedEmail];
    if (account == null) {
      throw AuthException('No account found for that email.');
    }
    if (_hash(password, account.passwordSalt) != account.passwordHash) {
      throw AuthException('Incorrect password.');
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentUserKey, normalizedEmail);
  }

  Future<void> logOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
  }

  Future<String?> getCurrentUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentUserKey);
  }

  String _normalizeAnswer(String answer) => answer.trim().toLowerCase();

  Future<String?> getSecurityQuestion(String email) async {
    final accounts = await _loadAccounts();
    return accounts[_normalizeEmail(email)]?.securityQuestion;
  }

  Future<bool> verifySecurityAnswer({required String email, required String answer}) async {
    final accounts = await _loadAccounts();
    final account = accounts[_normalizeEmail(email)];
    if (account == null) return false;
    return _hash(_normalizeAnswer(answer), account.securityAnswerSalt) == account.securityAnswerHash;
  }

  Future<void> resetPassword({required String email, required String newPassword}) async {
    if (newPassword.length < 6) {
      throw AuthException('Password must be at least 6 characters.');
    }
    final normalizedEmail = _normalizeEmail(email);
    final accounts = await _loadAccounts();
    final account = accounts[normalizedEmail];
    if (account == null) {
      throw AuthException('No account found for that email.');
    }
    final newSalt = _generateSalt();
    accounts[normalizedEmail] = UserAccount(
      email: account.email,
      passwordHash: _hash(newPassword, newSalt),
      passwordSalt: newSalt,
      securityQuestion: account.securityQuestion,
      securityAnswerHash: account.securityAnswerHash,
      securityAnswerSalt: account.securityAnswerSalt,
    );
    await _saveAccounts(accounts);
  }
}
