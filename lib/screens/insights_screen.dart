import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/finance_controller.dart';
import '../utils/categories.dart';
import '../utils/format.dart';
import '../widgets/charts/category_pie_chart.dart';
import '../widgets/charts/weekly_bar_chart.dart';
import '../widgets/empty_state.dart';
import '../routing/app_routes.dart';
import '../widgets/section_header.dart';
import 'insights/category_detail_screen.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final finance = context.watch<FinanceController>();
    final theme = Theme.of(context);

    if (finance.transactions.isEmpty) {
      return const EmptyState(
        title: 'No insights yet',
        subtitle: 'Add a few transactions and insights will show up here.',
        icon: Icons.insights,
      );
    }

    final byCategory = finance.expenseByCategory(
      since: DateTime.now().subtract(const Duration(days: 30)),
    );
    final topEntry = byCategory.entries.isEmpty
        ? null
        : (byCategory.entries.toList()
                ..sort((a, b) => b.value.compareTo(a.value)))
              .first;
    final delta = finance.weekOverWeekExpenseDelta();
    final deltaText = (delta * 100).toStringAsFixed(0);
    final deltaUp = delta > 0.02;
    final deltaDown = delta < -0.02;
    final deltaColor = deltaUp
        ? const Color(0xFFB42318)
        : deltaDown
        ? const Color(0xFF067647)
        : theme.colorScheme.onSurfaceVariant;

    final weekly = finance.last7DaysExpenseSeries();
    final weeklyTotal = weekly.fold<double>(0, (sum, v) => sum + v);
    final topCategory = topEntry == null ? null : categoryForName(topEntry.key);
    final topSpend = topEntry?.value ?? 0;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 110),
      children: [
        SectionHeader(
          title: 'Insights',
          subtitle: 'Trends, categories, and smart signals.',
          trailing: Wrap(
            spacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.monthlyReport),
                icon: const Icon(Icons.calendar_month),
                label: const Text('Report'),
              ),
              OutlinedButton.icon(
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.recurring),
                icon: const Icon(Icons.autorenew),
                label: const Text('Recurring'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'This week spend',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        formatCurrency(weeklyTotal),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'vs last week: $deltaText%',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: deltaColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: topCategory == null
                    ? null
                    : () {
                        Navigator.of(context).pushNamed(
                          AppRoutes.categoryDetail,
                          arguments: CategoryDetailArgs(
                            category: topCategory.name,
                          ),
                        );
                      },
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Top category',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            if (topCategory != null)
                              Hero(
                                tag: 'cat_${topCategory.name}',
                                child: Container(
                                  height: 34,
                                  width: 34,
                                  decoration: BoxDecoration(
                                    color: topCategory.color.withValues(
                                      alpha: 0.14,
                                    ),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(
                                    topCategory.icon,
                                    color: topCategory.color,
                                    size: 18,
                                  ),
                                ),
                              )
                            else
                              const SizedBox(height: 34, width: 34),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                topCategory?.name ?? '—',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          formatCompactCurrency(topSpend),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Weekly trend',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Last 7 days',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                WeeklyBarChart(values: weekly),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Spending by category',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Last 30 days',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                CategoryPieChart(expenseByCategory: byCategory),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Quick take',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _quickTakeText(
                    delta: delta,
                    topCategory: topCategory?.name,
                    topSpend: topSpend,
                  ),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _quickTakeText({
    required double delta,
    required String? topCategory,
    required double topSpend,
  }) {
    final categoryText = topCategory == null
        ? 'your categories'
        : '$topCategory (${formatCompactCurrency(topSpend)})';
    if (delta > 0.08) {
      return 'Spending is up compared to last week. Your biggest driver is $categoryText. Consider setting a small limit for that category for the next 3 days.';
    }
    if (delta < -0.08) {
      return 'Nice! Spending is down compared to last week. Keep the momentum—$categoryText is still the biggest area, so small wins there compound fast.';
    }
    return 'Spending is steady week to week. The biggest slice is $categoryText—if you want to optimize, start there.';
  }
}
