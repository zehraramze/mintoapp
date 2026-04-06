import 'package:flutter/foundation.dart';

import '../models/budget_limit.dart';
import '../repositories/budget_repository.dart';

/// Coordinates budget limits in-memory and persists them via [repository].
class BudgetController extends ChangeNotifier {
  BudgetController({required this.repository});

  final BudgetRepository repository;

  bool _isLoading = true;
  String? _error;
  List<BudgetLimit> _budgets = const [];

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<BudgetLimit> get budgets => _budgets;

  Future<void> init() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _budgets = await repository.loadBudgets();
    } catch (_) {
      _budgets = const [];
      _error = 'Failed to load budgets';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  double? limitForCategory(String category) {
    final match = _budgets.cast<BudgetLimit?>().firstWhere(
      (b) => b?.category.toLowerCase() == category.toLowerCase(),
      orElse: () => null,
    );
    return match?.monthlyLimit;
  }

  Future<void> setLimit({
    required String category,
    required double monthlyLimit,
  }) async {
    final normalized = category.trim();
    final next = <BudgetLimit>[
      BudgetLimit(category: normalized, monthlyLimit: monthlyLimit),
      ..._budgets.where(
        (b) => b.category.toLowerCase() != normalized.toLowerCase(),
      ),
    ];
    _budgets = next;
    notifyListeners();
    await repository.saveBudgets(_budgets);
  }

  Future<void> removeLimit(String category) async {
    _budgets = _budgets
        .where((b) => b.category.toLowerCase() != category.toLowerCase())
        .toList();
    notifyListeners();
    await repository.saveBudgets(_budgets);
  }
}
