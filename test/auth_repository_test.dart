import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:minto/core/app_constants.dart';
import 'package:minto/repositories/auth_repository.dart';

void main() {
  test('AuthRepository signup then login', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = AuthRepository();

    final user = await repo.signup(email: 'Test@Example.com', password: 'password');
    expect(user.email, 'test@example.com');

    await repo.logout();
    final loggedIn = await repo.login(email: 'test@example.com', password: 'password');
    expect(loggedIn.id, user.id);

    final session = await repo.loadSession();
    expect(session?.userId, user.id);
  });

  test('AuthRepository rejects duplicate email', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = AuthRepository();

    await repo.signup(email: 'a@b.com', password: 'password');
    expect(
      () => repo.signup(email: 'A@B.com', password: 'password'),
      throwsA(isA<AuthException>()),
    );
  });

  test('AuthRepository stores users under configured key', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = AuthRepository();
    await repo.signup(email: 'x@y.com', password: 'password');

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(AppConstants.storageKeyUsers), isNotNull);
    expect(prefs.getString(AppConstants.storageKeySession), isNotNull);
  });
}

