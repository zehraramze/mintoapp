import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_constants.dart';
import '../models/money_transaction.dart';
import '../models/savings_goal.dart';

/// Repository for finance data access.
///
/// Uses a first-run asset seed (`assets/mock/transactions.json`) then persists
/// user changes locally in `SharedPreferences`.
class FinanceRepository {
  Future<List<MoneyTransaction>> loadTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final seeded = prefs.getBool(AppConstants.storageKeySeeded) ?? false;
    if (!seeded) {
      final seededList = await _seedFromAssets();
      await saveTransactions(seededList);
      await prefs.setBool(AppConstants.storageKeySeeded, true);
      return seededList;
    }

    final raw = prefs.getString(AppConstants.storageKeyTransactions);
    if (raw == null || raw.trim().isEmpty) {
      return [];
    }

    final decoded = jsonDecode(raw) as List<dynamic>;
    final items = decoded
        .whereType<Map<String, dynamic>>()
        .map(MoneyTransaction.fromJson)
        .toList();
    items.sort((a, b) => b.date.compareTo(a.date));
    return items;
  }

  Future<void> saveTransactions(List<MoneyTransaction> transactions) async {
    final prefs = await SharedPreferences.getInstance();
    final data = transactions.map((t) => t.toJson()).toList();
    await prefs.setString(AppConstants.storageKeyTransactions, jsonEncode(data));
  }

  Future<SavingsGoal> loadGoal() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.storageKeyGoal);
    if (raw == null || raw.trim().isEmpty) {
      final goal = SavingsGoal.defaultForNow();
      await saveGoal(goal);
      return goal;
    }
    final stored = SavingsGoal.fromStorageString(raw);
    final nowKey = monthKeyFromDate(DateTime.now());
    if (stored.monthKey != nowKey) {
      final rolled = stored.copyWith(monthKey: nowKey);
      await saveGoal(rolled);
      return rolled;
    }
    return stored;
  }

  Future<void> saveGoal(SavingsGoal goal) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.storageKeyGoal, goal.toStorageString());
  }

  Future<List<MoneyTransaction>> _seedFromAssets() async {
    final raw = await rootBundle.loadString('assets/mock/transactions.json');
    final decoded = jsonDecode(raw) as List<dynamic>;
    final items = decoded
        .whereType<Map<String, dynamic>>()
        .map(MoneyTransaction.fromJson)
        .toList();
    items.sort((a, b) => b.date.compareTo(a.date));
    return items;
  }
}

