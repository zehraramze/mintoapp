import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/money_transaction.dart';
import '../../routing/app_routes.dart';
import '../../state/budget_controller.dart';
import '../../state/finance_controller.dart';
import '../../utils/categories.dart';
import '../../utils/format.dart';
import '../../widgets/category_budget_row.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/section_header.dart';

class BudgetsScreen extends StatelessWidget {
  const BudgetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final finance = context.watch<FinanceController>();
    final budgets = context.watch<BudgetController>();
    final theme = Theme.of(context);

    final month = DateTime.now();
    final monthExpenses = finance
        .transactionsForMonth(month)
        .where((t) => t.type == TransactionType.expense)
        .toList();
    final spentByCategory = <String, double>{};
    for (final t in monthExpenses) {
      spentByCategory[t.category] = (spentByCategory[t.category] ?? 0) + t.amount;
    }

    final categories = financeCategories.map((c) => c.name).toList()
      ..sort((a, b) => (spentByCategory[b] ?? 0).compareTo(spentByCategory[a] ?? 0));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Budgets'),
        actions: [
          IconButton(
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.recurring),
            icon: const Icon(Icons.autorenew),
            tooltip: 'Recurring',
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SafeArea(
        child: budgets.isLoading
            ? Center(
                child: CircularProgressIndicator(color: theme.colorScheme.primary),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                children: [
                  SectionHeader(
                    title: 'Monthly limits',
                    subtitle: 'Set limits per category. Minto flags overspending automatically.',
                    trailing: Text(
                      formatShortDate(DateTime(month.year, month.month, 1)),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            height: 44,
                            width: 44,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(Icons.tune, color: theme.colorScheme.primary),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Budgets are stored locally (mock feature).',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (monthExpenses.isEmpty)
                    const EmptyState(
                      title: 'No expenses this month',
                      subtitle: 'Add a few expense transactions to see budget progress.',
                      icon: Icons.trending_down,
                    )
                  else
                    Card(
                      child: Column(
                        children: [
                          for (var i = 0; i < categories.length; i++) ...[
                            CategoryBudgetRow(
                              category: categories[i],
                              spent: spentByCategory[categories[i]] ?? 0,
                              limit: budgets.limitForCategory(categories[i]),
                              onTap: () async {
                                await showModalBottomSheet<void>(
                                  context: context,
                                  isScrollControlled: true,
                                  useSafeArea: true,
                                  showDragHandle: true,
                                  builder: (_) => _BudgetEditSheet(category: categories[i]),
                                );
                              },
                            ),
                            if (i != categories.length - 1)
                              Divider(height: 1, color: theme.dividerColor.withValues(alpha: 0.25)),
                          ],
                        ],
                      ),
                    ),
                  const SizedBox(height: 90),
                ],
              ),
      ),
    );
  }
}

class _BudgetEditSheet extends StatefulWidget {
  const _BudgetEditSheet({required this.category});

  final String category;

  @override
  State<_BudgetEditSheet> createState() => _BudgetEditSheetState();
}

class _BudgetEditSheetState extends State<_BudgetEditSheet> {
  final _controller = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final budgets = context.read<BudgetController>();
    final current = budgets.limitForCategory(widget.category);
    if (current != null && current > 0) {
      _controller.text = current.toStringAsFixed(0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final budgets = context.read<BudgetController>();
    final meta = categoryForName(widget.category);

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 8,
        bottom: 16 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 44,
                width: 44,
                decoration: BoxDecoration(
                  color: meta.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(meta.icon, color: meta.color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Set monthly limit',
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
              ),
              IconButton(onPressed: _saving ? null : () => Navigator.pop(context), icon: const Icon(Icons.close)),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Limit for ${meta.name}',
              prefixIcon: const Icon(Icons.payments),
              helperText: 'Leave empty to remove the limit.',
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _saving
                      ? null
                      : () async {
                          setState(() => _saving = true);
                          await budgets.removeLimit(widget.category);
                          if (!context.mounted) return;
                          Navigator.pop(context);
                        },
                  child: const Text('Remove'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: _saving
                      ? null
                      : () async {
                          final raw = _controller.text.trim();
                          if (raw.isEmpty) {
                            setState(() => _saving = true);
                            await budgets.removeLimit(widget.category);
                            if (!context.mounted) return;
                            Navigator.pop(context);
                            return;
                          }
                          final parsed = double.tryParse(raw);
                          if (parsed == null || parsed <= 0) return;
                          setState(() => _saving = true);
                          await budgets.setLimit(category: widget.category, monthlyLimit: parsed);
                          if (!context.mounted) return;
                          Navigator.pop(context);
                        },
                  child: const Text('Save'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}

