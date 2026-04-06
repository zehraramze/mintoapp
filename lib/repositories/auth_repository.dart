import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_constants.dart';

/// A lightweight, local-only authentication repository.
///
/// This intentionally does not connect to a backend. It stores users and a
/// session locally for demo purposes.
class AuthRepository {
  Future<AuthSession?> loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.storageKeySession);
    if (raw == null || raw.trim().isEmpty) return null;
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return AuthSession.fromJson(map);
  }

  Future<void> saveSession(AuthSession? session) async {
    final prefs = await SharedPreferences.getInstance();
    if (session == null) {
      await prefs.remove(AppConstants.storageKeySession);
      return;
    }
    await prefs.setString(AppConstants.storageKeySession, jsonEncode(session.toJson()));
  }

  Future<List<AuthUser>> loadUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.storageKeyUsers);
    if (raw == null || raw.trim().isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .whereType<Map<String, dynamic>>()
        .map(AuthUser.fromJson)
        .toList();
  }

  Future<void> saveUsers(List<AuthUser> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      AppConstants.storageKeyUsers,
      jsonEncode(users.map((u) => u.toJson()).toList()),
    );
  }

  Future<AuthUser> signup({required String email, required String password}) async {
    final normalized = email.trim().toLowerCase();
    if (normalized.isEmpty) {
      throw const AuthException('Email is required');
    }
    if (password.length < 6) {
      throw const AuthException('Password must be at least 6 characters');
    }

    final users = await loadUsers();
    if (users.any((u) => u.email == normalized)) {
      throw const AuthException('Email is already registered');
    }

    final id = 'u_${DateTime.now().microsecondsSinceEpoch}';
    final salt = _randomSalt();
    final passwordHash = _hashPassword(password: password, salt: salt);

    final user = AuthUser(id: id, email: normalized, passwordHash: passwordHash, salt: salt);
    await saveUsers([user, ...users]);
    await saveSession(AuthSession(userId: user.id));
    return user;
  }

  Future<AuthUser> login({required String email, required String password}) async {
    final normalized = email.trim().toLowerCase();
    final users = await loadUsers();
    final user = users.cast<AuthUser?>().firstWhere(
          (u) => u?.email == normalized,
          orElse: () => null,
        );
    if (user == null) {
      throw const AuthException('No account found for that email');
    }
    final expected = _hashPassword(password: password, salt: user.salt);
    if (expected != user.passwordHash) {
      throw const AuthException('Incorrect password');
    }
    await saveSession(AuthSession(userId: user.id));
    return user;
  }

  Future<void> logout() async {
    await saveSession(null);
  }

  String _hashPassword({required String password, required String salt}) {
    final bytes = utf8.encode('$salt::$password');
    return sha256.convert(bytes).toString();
  }

  String _randomSalt() {
    final now = DateTime.now().microsecondsSinceEpoch;
    final entropy = '$now:${kIsWeb ? 'web' : 'native'}';
    return sha256.convert(utf8.encode(entropy)).toString().substring(0, 16);
  }
}

/// A stored user record for local-only authentication.
class AuthUser {
  const AuthUser({
    required this.id,
    required this.email,
    required this.passwordHash,
    required this.salt,
  });

  final String id;
  final String email;
  final String passwordHash;
  final String salt;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'passwordHash': passwordHash,
      'salt': salt,
    };
  }

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: (json['id'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      passwordHash: (json['passwordHash'] ?? '').toString(),
      salt: (json['salt'] ?? '').toString(),
    );
  }
}

/// A minimal session object persisted locally.
class AuthSession {
  const AuthSession({required this.userId});

  final String userId;

  Map<String, dynamic> toJson() => {'userId': userId};

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(userId: (json['userId'] ?? '').toString());
  }
}

/// Auth domain exception used by `AuthRepository`.
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

