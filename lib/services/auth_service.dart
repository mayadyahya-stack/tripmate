import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/database/database_helper.dart';
import '../models/user.dart';

/// خدمة المصادقة - تسجيل الدخول وإنشاء الحساب
class AuthService {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  static const String _currentUserIdKey = 'current_user_id';
  static const String _isLoggedInKey = 'is_logged_in';

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// إنشاء حساب جديد
  Future<User> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    final db = await _dbHelper.database;
    final passwordHash = _hashPassword(password);
    final now = DateTime.now().toIso8601String();

    final id = await db.insert('users', {
      'email': email.trim().toLowerCase(),
      'password_hash': passwordHash,
      'name': name.trim(),
      'created_at': now,
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_currentUserIdKey, id);
    await prefs.setBool(_isLoggedInKey, true);

    return User(
      id: id,
      email: email.trim().toLowerCase(),
      name: name.trim(),
      createdAt: DateTime.parse(now),
    );
  }

  /// تسجيل الدخول
  Future<User?> login({
    required String email,
    required String password,
  }) async {
    final db = await _dbHelper.database;
    final passwordHash = _hashPassword(password);
    final emailLower = email.trim().toLowerCase();

    final maps = await db.query(
      'users',
      where: 'email = ? AND password_hash = ?',
      whereArgs: [emailLower, passwordHash],
    );

    if (maps.isEmpty) return null;

    final user = User.fromMap(maps.first);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_currentUserIdKey, user.id!);
    await prefs.setBool(_isLoggedInKey, true);

    return user;
  }

  /// تسجيل الخروج
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserIdKey);
    await prefs.setBool(_isLoggedInKey, false);
  }

  /// الحصول على المستخدم الحالي
  Future<User?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool(_isLoggedInKey) ?? false;
    if (!isLoggedIn) return null;

    final userId = prefs.getInt(_currentUserIdKey);
    if (userId == null) return null;

    final db = await _dbHelper.database;
    final maps = await db.query('users', where: 'id = ?', whereArgs: [userId]);
    if (maps.isEmpty) return null;

    return User.fromMap(maps.first);
  }

  /// التحقق من وجود مستخدم مسجل دخوله
  Future<bool> isLoggedIn() async {
    final user = await getCurrentUser();
    return user != null;
  }

  /// التحقق من وجود البريد الإلكتروني
  Future<bool> isEmailExists(String email) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
    );
    return maps.isNotEmpty;
  }
}
