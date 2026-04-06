import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/money_transaction.dart';
import '../models/recurring_pattern.dart';
import '../models/savings_goal.dart';
import '../repositories/finance_repository.dart';

class FinanceController extends ChangeNotifier {
  /// Creates a controller backed by the provided [repository].
  FinanceController({required this.repository});

  final FinanceRepository repository;

  bool _isLoading = true;
  String? _error;
  List<MoneyTransaction> _transactions = const [];
  SavingsGoal _goal = SavingsGoal.defaultForNow();

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<MoneyTransaction> get transactions => _transactions;
  SavingsGoal get goal => _goal;

  Future<void> init() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _goal = await repository.loadGoal();
      _transactions = await repository.loadTransactions();
    } catch (e) {
      _error = 'Failed to load data';
      _transactions = const [];
      _goal = SavingsGoal.defaultForNow();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTransaction(MoneyTransaction t) async {
    _transactions = [t, ..._transactions]
      ..sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
    await repository.saveTransactions(_transactions);
  }

  Future<void> updateTransaction(MoneyTransaction t) async {
    _transactions =
        _transactions
            .map((existing) => existing.id == t.id ? t : existing)
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
    await repository.saveTransactions(_transactions);
  }

  Future<void> deleteTransaction(String id) async {
    _transactions = _transactions.where((t) => t.id != id).toList();
    notifyListeners();
    await repository.saveTransactions(_transactions);
  }

  Future<void> updateGoalTarget(double targetAmount) async {
    _goal = _goal.copyWith(targetAmount: targetAmount);
    notifyListeners();
    await repository.saveGoal(_goal);
  }

  double get totalIncome => _transactions
      .where((t) => t.type == TransactionType.income)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get totalExpenses => _transactions
      .where((t) => t.type == TransactionType.expense)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get currentBalance => totalIncome - totalExpenses;

  List<MoneyTransaction> get recentTransactions {
    return _transactions.take(5).toList();
  }

  double netSavingsForMonth(DateTime now) {
    final start = DateTime(now.year, now.month, 1);
    final end = DateTime(now.year, now.month + 1, 1);
    final monthTx = _transactions.where(
      (t) =>
          t.date.isAfter(start.subtract(const Duration(milliseconds: 1))) &&
          t.date.isBefore(end),
    );
    final income = monthTx
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (sum, t) => sum + t.amount);
    final expenses = monthTx
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (sum, t) => sum + t.amount);
    return income - expenses;
  }

  double get savingsProgress {
    final saved = max(0.0, netSavingsForMonth(DateTime.now()));
    if (_goal.targetAmount <= 0) return 0;
    return (saved / _goal.targetAmount).clamp(0.0, 1.0);
  }

  Map<String, double> expenseByCategory({DateTime? since}) {
    final tx = _transactions.where((t) => t.type == TransactionType.expense);
    final filtered = since == null
        ? tx
        : tx.where((t) => t.date.isAfter(since));
    final map = <String, double>{};
    for (final t in filtered) {
      map[t.category] = (map[t.category] ?? 0) + t.amount;
    }
    return map;
  }

  List<double> last7DaysExpenseSeries() {
    final now = DateTime.now();
    final days = List.generate(7, (i) {
      final d = DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(Duration(days: 6 - i));
      return d;
    });

    final totals = List<double>.filled(7, 0);
    for (final t in _transactions.where(
      (t) => t.type == TransactionType.expense,
    )) {
      for (var i = 0; i < days.length; i++) {
        final d = days[i];
        final start = d;
        final end = d.add(const Duration(days: 1));
        if (t.date.isAfter(start.subtract(const Duration(milliseconds: 1))) &&
            t.date.isBefore(end)) {
          totals[i] += t.amount;
          break;
        }
      }
    }
    return totals;
  }

  int noSpendStreakDays() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final expenseDays = <String>{};
    for (final t in _transactions.where(
      (t) => t.type == TransactionType.expense,
    )) {
      final d = DateTime(t.date.year, t.date.month, t.date.day);
      expenseDays.add(d.toIso8601String());
    }

    var streak = 0;
    for (var i = 0; i < 365; i++) {
      final d = today.subtract(Duration(days: i));
      final key = d.toIso8601String();
      if (expenseDays.contains(key)) {
        break;
      }
      streak++;
    }
    return streak;
  }

  double weekOverWeekExpenseDelta() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final startThis = today.subtract(const Duration(days: 6));
    final startLast = today.subtract(const Duration(days: 13));
    final endLast = today.subtract(const Duration(days: 7));

    double sumRange(DateTime start, DateTime end) {
      return _transactions
          .where((t) => t.type == TransactionType.expense)
          .where(
            (t) =>
                t.date.isAfter(
                  start.subtract(const Duration(milliseconds: 1)),
                ) &&
                t.date.isBefore(end.add(const Duration(days: 1))),
          )
          .fold(0.0, (sum, t) => sum + t.amount);
    }

    final thisWeek = sumRange(startThis, today);
    final lastWeek = sumRange(startLast, endLast);
    if (lastWeek == 0) return thisWeek == 0 ? 0 : 1;
    return (thisWeek - lastWeek) / lastWeek;
  }

  List<MoneyTransaction> transactionsForMonth(DateTime month) {
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 1);
    return _transactions
        .where(
          (t) =>
              t.date.isAfter(start.subtract(const Duration(milliseconds: 1))) &&
              t.date.isBefore(end),
        )
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  Map<String, double> expenseByCategoryForMonth(DateTime month) {
    final tx = transactionsForMonth(
      month,
    ).where((t) => t.type == TransactionType.expense);
    final map = <String, double>{};
    for (final t in tx) {
      map[t.category] = (map[t.category] ?? 0) + t.amount;
    }
    return map;
  }

  List<MoneyTransaction> topExpensesForMonth(DateTime month, {int count = 5}) {
    final tx =
        transactionsForMonth(
            month,
          ).where((t) => t.type == TransactionType.expense).toList()
          ..sort((a, b) => b.amount.compareTo(a.amount));
    return tx.take(count).toList();
  }

  List<RecurringPattern> recurringPatterns({int minCount = 3}) {
    final groups = <String, List<MoneyTransaction>>{};
    for (final t in _transactions) {
      if (t.type != TransactionType.expense) continue;
      final note = t.note.trim().isEmpty ? t.category : t.note.trim();
      final bucket = (t.amount * 2).round() / 2;
      final key = '${t.category.toLowerCase()}|${note.toLowerCase()}|$bucket';
      groups.putIfAbsent(key, () => []).add(t);
    }

    final patterns = <RecurringPattern>[];
    for (final entry in groups.entries) {
      final tx = entry.value;
      if (tx.length < minCount) continue;
      tx.sort((a, b) => a.date.compareTo(b.date));
      final avg = tx.fold<double>(0, (s, t) => s + t.amount) / tx.length;
      final label = tx.first.note.trim().isEmpty
          ? tx.first.category
          : tx.first.note.trim();
      patterns.add(
        RecurringPattern(
          label: label,
          category: tx.first.category,
          averageAmount: avg,
          count: tx.length,
        ),
      );
    }

    patterns.sort((a, b) => b.count.compareTo(a.count));
    return patterns.take(8).toList();
  }
}
