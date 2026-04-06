import 'package:flutter/foundation.dart';

import '../core/app_constants.dart';
import '../repositories/auth_repository.dart';

/// Coordinates authentication state for the UI.
class AuthController extends ChangeNotifier {
  AuthController({required this.repository});

  final AuthRepository repository;

  bool _isLoading = true;
  String? _error;
  AuthSession? _session;

  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _session != null;
  AuthSession? get session => _session;

  Future<void> init() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _session = await repository.loadSession();
    } catch (_) {
      _session = null;
      _error = 'Failed to load session';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> login({required String email, required String password}) async {
    _error = null;
    notifyListeners();
    try {
      final user = await repository.login(email: email, password: password);
      _session = AuthSession(userId: user.id);
    } on AuthException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Login failed';
    } finally {
      notifyListeners();
    }
  }

  Future<void> signup({required String email, required String password}) async {
    _error = null;
    notifyListeners();
    try {
      final user = await repository.signup(email: email, password: password);
      _session = AuthSession(userId: user.id);
    } on AuthException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Signup failed';
    } finally {
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await repository.logout();
    _session = null;
    notifyListeners();
  }

  Future<void> loginDemo() async {
    _error = null;
    notifyListeners();
    try {
      final user = await repository.login(
        email: AppConstants.demoEmail,
        password: AppConstants.demoPassword,
      );
      _session = AuthSession(userId: user.id);
    } on AuthException catch (e) {
      if (e.message.toLowerCase().contains('no account')) {
        final user = await repository.signup(
          email: AppConstants.demoEmail,
          password: AppConstants.demoPassword,
        );
        _session = AuthSession(userId: user.id);
      } else {
        _error = e.message;
      }
    } catch (_) {
      _error = 'Demo login failed';
    } finally {
      notifyListeners();
    }
  }
}
