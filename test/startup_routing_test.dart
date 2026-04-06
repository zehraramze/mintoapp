import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:minto/app.dart';
import 'package:minto/core/app_constants.dart';
import 'package:minto/repositories/auth_repository.dart';
import 'package:minto/repositories/finance_repository.dart';
import 'package:minto/repositories/onboarding_repository.dart';
import 'package:minto/state/auth_controller.dart';
import 'package:minto/state/finance_controller.dart';
import 'package:minto/state/theme_controller.dart';

Future<void> _pumpApp(WidgetTester tester, Map<String, Object> prefs) async {
  final merged = <String, Object>{
    AppConstants.storageKeySeeded: true,
    AppConstants.storageKeyTransactions: '[]',
    AppConstants.storageKeyGoal: '',
    ...prefs,
  };
  SharedPreferences.setMockInitialValues(merged);

  final financeRepository = FinanceRepository();
  final financeController = FinanceController(repository: financeRepository);
  await financeController.init();

  final authRepository = AuthRepository();
  final authController = AuthController(repository: authRepository);
  await authController.init();

  final themeController = ThemeController();
  await themeController.init();

  final onboardingRepository = OnboardingRepository();

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider.value(value: financeRepository),
        ChangeNotifierProvider.value(value: financeController),
        Provider.value(value: authRepository),
        ChangeNotifierProvider.value(value: authController),
        Provider.value(value: onboardingRepository),
        ChangeNotifierProvider.value(value: themeController),
      ],
      child: const MintoApp(),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump(const Duration(milliseconds: 600));
}

void main() {
  testWidgets('Routes to onboarding when not seen', (tester) async {
    await _pumpApp(tester, {AppConstants.storageKeyOnboardingSeen: false});
    expect(find.text('Track daily habits'), findsOneWidget);
  });

  testWidgets('Routes to login when onboarding seen and no session', (
    tester,
  ) async {
    await _pumpApp(tester, {AppConstants.storageKeyOnboardingSeen: true});
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
  });
}
