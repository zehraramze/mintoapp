import 'package:intl/intl.dart';

enum TransactionType { income, expense }

/// Parses a string into a [TransactionType].
TransactionType transactionTypeFromString(String value) {
  switch (value.toLowerCase()) {
    case 'income':
      return TransactionType.income;
    case 'expense':
      return TransactionType.expense;
  }
  return TransactionType.expense;
}

/// Serializes a [TransactionType] into a stable string.
String transactionTypeToString(TransactionType type) {
  switch (type) {
    case TransactionType.income:
      return 'income';
    case TransactionType.expense:
      return 'expense';
  }
}

/// Represents an income or expense entry.
class MoneyTransaction {
  const MoneyTransaction({
    required this.id,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    required this.note,
  });

  final String id;
  final double amount;
  final TransactionType type;
  final String category;
  final DateTime date;
  final String note;

  MoneyTransaction copyWith({
    String? id,
    double? amount,
    TransactionType? type,
    String? category,
    DateTime? date,
    String? note,
  }) {
    return MoneyTransaction(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      category: category ?? this.category,
      date: date ?? this.date,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'type': transactionTypeToString(type),
      'category': category,
      'date': date.toUtc().toIso8601String(),
      'note': note,
    };
  }

  factory MoneyTransaction.fromJson(Map<String, dynamic> json) {
    return MoneyTransaction(
      id: (json['id'] ?? '').toString(),
      amount: (json['amount'] as num).toDouble(),
      type: transactionTypeFromString((json['type'] ?? '').toString()),
      category: (json['category'] ?? 'Other').toString(),
      date: DateTime.parse((json['date'] ?? '').toString()).toLocal(),
      note: (json['note'] ?? '').toString(),
    );
  }

  String get signedCurrency {
    final formatted = NumberFormat.simpleCurrency().format(amount);
    return type == TransactionType.expense ? '-$formatted' : '+$formatted';
  }
}
