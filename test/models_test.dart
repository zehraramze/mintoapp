import 'package:flutter_test/flutter_test.dart';

import 'package:minto/models/money_transaction.dart';
import 'package:minto/models/savings_goal.dart';

void main() {
  test('MoneyTransaction serializes and deserializes', () {
    final tx = MoneyTransaction(
      id: 'id1',
      amount: 12.34,
      type: TransactionType.expense,
      category: 'Dining',
      date: DateTime(2026, 4, 6, 12, 0),
      note: 'Lunch',
    );

    final json = tx.toJson();
    final roundTrip = MoneyTransaction.fromJson(json);

    expect(roundTrip.id, tx.id);
    expect(roundTrip.amount, tx.amount);
    expect(roundTrip.type, tx.type);
    expect(roundTrip.category, tx.category);
    expect(roundTrip.note, tx.note);
    expect(roundTrip.date.year, tx.date.year);
    expect(roundTrip.date.month, tx.date.month);
    expect(roundTrip.date.day, tx.date.day);
  });

  test('SavingsGoal stores and restores', () {
    final goal = SavingsGoal(targetAmount: 900, monthKey: '2026-04');
    final stored = goal.toStorageString();
    final restored = SavingsGoal.fromStorageString(stored);

    expect(restored.targetAmount, 900);
    expect(restored.monthKey, '2026-04');
  });
}

