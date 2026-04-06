/// Centralized configuration constants for the app.
///
/// Keep all backend configuration, API endpoints, timeouts, and storage keys in
/// one place to ensure single-source maintenance.
class AppConstants {
  AppConstants._();

  static const String appName = 'Minto';

  /// Demo login used by the local-only authentication flow.
  ///
  /// This account is created on-device the first time you tap "Use demo".
  static const String demoEmail = 'demo@minto.app';
  static const String demoPassword = 'password';

  static const String backendBaseUrl = 'https://example.com';

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 20);

  static const String apiV1 = '/api/v1';
  static const String endpointLogin = '$apiV1/auth/login';
  static const String endpointSignup = '$apiV1/auth/signup';
  static const String endpointTransactions = '$apiV1/transactions';
  static const String endpointInsights = '$apiV1/insights';

  static const String storageKeyTransactions = 'minto.transactions.v1';
  static const String storageKeyGoal = 'minto.goal.v1';
  static const String storageKeySeeded = 'minto.seeded.v1';
  static const String storageKeyUsers = 'minto.users.v1';
  static const String storageKeySession = 'minto.session.v1';
  static const String storageKeyOnboardingSeen = 'minto.onboarding.seen.v1';
  static const String storageKeyThemeMode = 'minto.theme.mode.v1';
  static const String storageKeyBudgets = 'minto.budgets.v1';
}
