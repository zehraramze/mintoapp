/// A lightweight recurring spending signal inferred from the transaction list.
class RecurringPattern {
  const RecurringPattern({
    required this.label,
    required this.category,
    required this.averageAmount,
    required this.count,
  });

  final String label;
  final String category;
  final double averageAmount;
  final int count;
}

