import 'dart:convert';

String monthKeyFromDate(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  return '$y-$m';
}

/// A simple monthly savings goal.
class SavingsGoal {
  const SavingsGoal({
    required this.targetAmount,
    required this.monthKey,
  });

  final double targetAmount;
  final String monthKey;

  SavingsGoal copyWith({
    double? targetAmount,
    String? monthKey,
  }) {
    return SavingsGoal(
      targetAmount: targetAmount ?? this.targetAmount,
      monthKey: monthKey ?? this.monthKey,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'targetAmount': targetAmount,
      'monthKey': monthKey,
    };
  }

  factory SavingsGoal.fromJson(Map<String, dynamic> json) {
    final amount = (json['targetAmount'] as num?)?.toDouble() ?? 500.0;
    final mk = (json['monthKey'] ?? monthKeyFromDate(DateTime.now())).toString();
    return SavingsGoal(targetAmount: amount, monthKey: mk);
  }

  static SavingsGoal defaultForNow() {
    return SavingsGoal(targetAmount: 500.0, monthKey: monthKeyFromDate(DateTime.now()));
  }

  String toStorageString() => jsonEncode(toJson());

  static SavingsGoal fromStorageString(String value) {
    return SavingsGoal.fromJson(jsonDecode(value) as Map<String, dynamic>);
  }
}
