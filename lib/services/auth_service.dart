import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:inventory_app/model/user_model.dart';
import 'package:inventory_app/repository/user_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Local authentication against the users table.
///
/// Methods that can fail return an error message, or null on success.
class AuthService {
  static const _sessionKey = 'user_id';

  static Future<String?> register(
    String name,
    String email,
    String password,
  ) async {
    final normalized = _normalize(email);
    if (await UserRepository.findByEmail(normalized) != null) {
      return 'Ese correo ya está registrado.';
    }

    final id = await UserRepository.insert(
      UserModel(
        name: name.trim(),
        email: normalized,
        passwordHash: _hash(password, _newSalt()),
      ),
    );
    await _startSession(id);
    return null;
  }

  static Future<String?> login(String email, String password) async {
    final user = await UserRepository.findByEmail(_normalize(email));
    final salt = user?.passwordHash.split(':').first;
    if (user == null || _hash(password, salt!) != user.passwordHash) {
      return 'Correo o contraseña incorrectos.';
    }

    await _startSession(user.id!);
    return null;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }

  static Future<UserModel?> currentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt(_sessionKey);
    return id == null ? null : UserRepository.findById(id);
  }

  static Future<void> _startSession(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_sessionKey, userId);
  }

  static String _normalize(String email) => email.trim().toLowerCase();

  static String _newSalt() {
    final random = Random.secure();
    return base64Url.encode(List.generate(16, (_) => random.nextInt(256)));
  }

  /// Stored as "salt:sha256(salt + password)".
  static String _hash(String password, String salt) =>
      '$salt:${sha256.convert(utf8.encode('$salt$password'))}';
}
