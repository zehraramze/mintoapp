/// A simple monthly budget limit per category.
class BudgetLimit {
  const BudgetLimit({required this.category, required this.monthlyLimit});

  final String category;
  final double monthlyLimit;

  Map<String, dynamic> toJson() {
    return {
      'category': category,
      'monthlyLimit': monthlyLimit,
    };
  }

  factory BudgetLimit.fromJson(Map<String, dynamic> json) {
    return BudgetLimit(
      category: (json['category'] ?? 'Other').toString(),
      monthlyLimit: (json['monthlyLimit'] as num?)?.toDouble() ?? 0,
    );
  }
}

