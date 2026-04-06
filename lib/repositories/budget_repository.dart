import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_constants.dart';
import '../models/budget_limit.dart';

/// Repository for storing per-category monthly budget limits.
class BudgetRepository {
  Future<List<BudgetLimit>> loadBudgets() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.storageKeyBudgets);
    if (raw == null || raw.trim().isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(BudgetLimit.fromJson)
        .toList();
  }

  Future<void> saveBudgets(List<BudgetLimit> budgets) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      AppConstants.storageKeyBudgets,
      jsonEncode(budgets.map((b) => b.toJson()).toList()),
    );
  }
}

