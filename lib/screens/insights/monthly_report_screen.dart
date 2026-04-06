import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/money_transaction.dart';
import '../../state/finance_controller.dart';
import '../../utils/format.dart';
import '../../widgets/charts/category_pie_chart.dart';
import '../../widgets/section_header.dart';
import '../../widgets/transaction_tile.dart';
import '../transaction_form_sheet.dart';

class MonthlyReportScreen extends StatefulWidget {
  const MonthlyReportScreen({super.key});

  @override
  State<MonthlyReportScreen> createState() => _MonthlyReportScreenState();
}

class _MonthlyReportScreenState extends State<MonthlyReportScreen> {
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month, 1);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final finance = context.watch<FinanceController>();

    final tx = finance.transactionsForMonth(_month);
    final income = tx
        .where((t) => t.type == TransactionType.income)
        .fold<double>(0, (s, t) => s + t.amount);
    final expenses = tx
        .where((t) => t.type == TransactionType.expense)
        .fold<double>(0, (s, t) => s + t.amount);
    final net = income - expenses;

    final byCategory = finance.expenseByCategoryForMonth(_month);
    final topExpenses = finance.topExpensesForMonth(_month, count: 6);

    return Scaffold(
      appBar: AppBar(title: const Text('Monthly report')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          children: [
            SectionHeader(
              title: 'Summary',
              subtitle: 'Income, expenses, and net for the selected month.',
              trailing: _MonthPicker(
                value: _month,
                onChanged: (m) => setState(() => _month = m),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    _MetricRow(
                      label: 'Income',
                      value: formatCurrency(income),
                      color: const Color(0xFF067647),
                    ),
                    const SizedBox(height: 8),
                    _MetricRow(
                      label: 'Expenses',
                      value: formatCurrency(expenses),
                      color: const Color(0xFFB42318),
                    ),
                    const SizedBox(height: 8),
                    Divider(
                      height: 1,
                      color: theme.dividerColor.withValues(alpha: 0.25),
                    ),
                    const SizedBox(height: 8),
                    _MetricRow(
                      label: 'Net',
                      value: formatCurrency(net),
                      color: net >= 0
                          ? const Color(0xFF067647)
                          : const Color(0xFFB42318),
                      strong: true,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            SectionHeader(
              title: 'Category breakdown',
              subtitle: 'Where your money went.',
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: CategoryPieChart(expenseByCategory: byCategory),
              ),
            ),
            const SizedBox(height: 12),
            SectionHeader(
              title: 'Top expenses',
              subtitle: 'Largest single transactions this month.',
              trailing: Text(
                '${tx.where((t) => t.type == TransactionType.expense).length} items',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  for (var i = 0; i < topExpenses.length; i++) ...[
                    TransactionTile(
                      transaction: topExpenses[i],
                      onTap: () async {
                        await showModalBottomSheet<void>(
                          context: context,
                          isScrollControlled: true,
                          useSafeArea: true,
                          showDragHandle: true,
                          builder: (_) =>
                              TransactionFormSheet(existing: topExpenses[i]),
                        );
                      },
                    ),
                    if (i != topExpenses.length - 1)
                      Divider(
                        height: 1,
                        color: theme.dividerColor.withValues(alpha: 0.25),
                      ),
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

class _MetricRow extends StatelessWidget {
  const _MetricRow({
    required this.label,
    required this.value,
    required this.color,
    this.strong = false,
  });

  final String label;
  final String value;
  final Color color;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: strong ? FontWeight.w900 : FontWeight.w700,
            ),
          ),
        ),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: strong ? FontWeight.w900 : FontWeight.w800,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _MonthPicker extends StatelessWidget {
  const _MonthPicker({required this.value, required this.onChanged});

  final DateTime value;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final months = List.generate(6, (i) {
      final d = DateTime(now.year, now.month - i, 1);
      return d;
    });

    String label(DateTime d) {
      final monthName = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ][d.month - 1];
      return '$monthName ${d.year}';
    }

    return DropdownButtonHideUnderline(
      child: DropdownButton<DateTime>(
        value: months.firstWhere(
          (m) => m.year == value.year && m.month == value.month,
          orElse: () => months.first,
        ),
        items: months
            .map(
              (m) =>
                  DropdownMenuItem<DateTime>(value: m, child: Text(label(m))),
            )
            .toList(),
        onChanged: (m) {
          if (m == null) return;
          onChanged(m);
        },
      ),
    );
  }
}
