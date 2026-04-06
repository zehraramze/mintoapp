import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/finance_controller.dart';
import '../../utils/categories.dart';
import '../../widgets/transaction_tile.dart';
import '../transaction_form_sheet.dart';

/// Arguments required to render a category detail screen.
class CategoryDetailArgs {
  const CategoryDetailArgs({required this.category});

  final String category;
}

/// Detail view for a single category, with a hero transition.
class CategoryDetailScreen extends StatelessWidget {
  const CategoryDetailScreen({super.key, required this.args});

  final CategoryDetailArgs args;

  @override
  Widget build(BuildContext context) {
    final finance = context.watch<FinanceController>();
    final theme = Theme.of(context);
    final category = categoryForName(args.category);
    final tx = finance.transactions
        .where((t) => t.category.toLowerCase() == args.category.toLowerCase())
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text(category.name)),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Hero(
                        tag: 'cat_${category.name}',
                        child: Container(
                          height: 52,
                          width: 52,
                          decoration: BoxDecoration(
                            color: category.color.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Icon(category.icon, color: category.color),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${tx.length} transaction${tx.length == 1 ? '' : 's'}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                itemBuilder: (context, index) {
                  final t = tx[index];
                  return Card(
                    child: TransactionTile(
                      transaction: t,
                      onTap: () async {
                        await showModalBottomSheet<void>(
                          context: context,
                          isScrollControlled: true,
                          useSafeArea: true,
                          showDragHandle: true,
                          builder: (_) => TransactionFormSheet(existing: t),
                        );
                      },
                    ),
                  );
                },
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 10),
                itemCount: tx.length,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
