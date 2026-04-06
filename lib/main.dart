import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'repositories/auth_repository.dart';
import 'repositories/budget_repository.dart';
import 'repositories/finance_repository.dart';
import 'repositories/onboarding_repository.dart';
import 'state/auth_controller.dart';
import 'state/budget_controller.dart';
import 'state/finance_controller.dart';
import 'state/theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final financeRepository = FinanceRepository();
  final financeController = FinanceController(repository: financeRepository);
  await financeController.init();

  final authRepository = AuthRepository();
  final authController = AuthController(repository: authRepository);
  await authController.init();

  final themeController = ThemeController();
  await themeController.init();

  final onboardingRepository = OnboardingRepository();

  final budgetRepository = BudgetRepository();
  final budgetController = BudgetController(repository: budgetRepository);
  await budgetController.init();

  runApp(
    MultiProvider(
      providers: [
        Provider.value(value: financeRepository),
        ChangeNotifierProvider.value(value: financeController),
        Provider.value(value: budgetRepository),
        ChangeNotifierProvider.value(value: budgetController),
        Provider.value(value: authRepository),
        ChangeNotifierProvider.value(value: authController),
        Provider.value(value: onboardingRepository),
        ChangeNotifierProvider.value(value: themeController),
      ],
      child: const MintoApp(),
    ),
  );
}
