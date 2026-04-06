import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:minto/repositories/budget_repository.dart';
import 'package:minto/repositories/finance_repository.dart';
import 'package:minto/state/budget_controller.dart';
import 'package:minto/state/finance_controller.dart';
import 'package:minto/screens/goals/budgets_screen.dart';

void main() {
  testWidgets('Budgets screen renders list shell', (tester) async {
    SharedPreferences.setMockInitialValues({
      'minto.seeded.v1': true,
      'minto.transactions.v1': '[]',
      'minto.budgets.v1': '[]',
    });

    final financeRepo = FinanceRepository();
    final finance = FinanceController(repository: financeRepo);
    await finance.init();

    final budgetRepo = BudgetRepository();
    final budgets = BudgetController(repository: budgetRepo);
    await budgets.init();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: finance),
          ChangeNotifierProvider.value(value: budgets),
        ],
        child: const MaterialApp(home: BudgetsScreen()),
      ),
    );
    await tester.pump();

    expect(find.text('Budgets'), findsOneWidget);
    expect(find.text('Monthly limits'), findsOneWidget);
  });
}

