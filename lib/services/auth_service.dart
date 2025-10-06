import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class AuthService {
  static const String _usersKey = 'users';
  static const String _currentUserKey = 'current_user';

  // Inisialisasi dengan user admin default
  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString(_usersKey);

    if (usersJson == null) {
      // Buat admin default
      final adminUser = User(
        id: '1',
        username: 'admin',
        email: 'admin@advokat.com',
        password: 'admin123', // Dalam production, gunakan hash password!
        role: 'admin',
        nama: 'Administrator',
        createdAt: DateTime.now(),
      );

      await _saveUsers([adminUser]);
    }
  }

  // Register user baru
  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    required String nama,
    String role = 'user',
  }) async {
    try {
      final users = await _getUsers();

      // Cek apakah username sudah ada
      if (users.any((u) => u.username == username)) {
        return {'success': false, 'message': 'Username sudah digunakan'};
      }

      // Cek apakah email sudah ada
      if (users.any((u) => u.email == email)) {
        return {'success': false, 'message': 'Email sudah terdaftar'};
      }

      // Buat user baru
      final newUser = User(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        username: username,
        email: email,
        password: password, // Dalam production, hash password!
        role: role,
        nama: nama,
        createdAt: DateTime.now(),
      );

      users.add(newUser);
      await _saveUsers(users);

      return {'success': true, 'message': 'Registrasi berhasil'};
    } catch (e) {
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  // Login
  Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      final users = await _getUsers();

      final user = users.firstWhere(
            (u) => u.username == username && u.password == password,
        orElse: () => throw Exception('User tidak ditemukan'),
      );

      // Simpan session
      await _saveCurrentUser(user);

      return {
        'success': true,
        'message': 'Login berhasil',
        'user': user,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Username atau password salah',
      };
    }
  }

  // Logout
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
  }

  // Get current user (cek session)
  Future<User?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_currentUserKey);

    if (userJson == null) return null;

    return User.fromJson(jsonDecode(userJson));
  }

  // Check apakah user sudah login
  Future<bool> isLoggedIn() async {
    final user = await getCurrentUser();
    return user != null;
  }

  // Private methods
  Future<List<User>> _getUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString(_usersKey);

    if (usersJson == null) return [];

    final List<dynamic> decoded = jsonDecode(usersJson);
    return decoded.map((json) => User.fromJson(json)).toList();
  }

  Future<void> _saveUsers(List<User> users) async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = jsonEncode(users.map((u) => u.toJson()).toList());
    await prefs.setString(_usersKey, usersJson);
  }

  Future<void> _saveCurrentUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = jsonEncode(user.toJson());
    await prefs.setString(_currentUserKey, userJson);
  }
}