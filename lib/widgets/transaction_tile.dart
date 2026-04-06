import 'package:flutter/material.dart';

import '../models/money_transaction.dart';
import '../utils/categories.dart';
import '../utils/format.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.transaction,
    this.onTap,
  });

  final MoneyTransaction transaction;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final category = categoryForName(transaction.category);
    final isExpense = transaction.type == TransactionType.expense;
    final amountColor = isExpense ? const Color(0xFFB42318) : const Color(0xFF067647);
    final signed = (isExpense ? '-' : '+') + formatCurrency(transaction.amount);

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      leading: Container(
        height: 44,
        width: 44,
        decoration: BoxDecoration(
          color: category.color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(category.icon, color: category.color),
      ),
      title: Text(
        transaction.note.isEmpty ? transaction.category : transaction.note,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
      ),
      subtitle: Text('${transaction.category} • ${formatShortDate(transaction.date)}'),
      trailing: Text(
        signed,
        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800, color: amountColor),
      ),
    );
  }
}

