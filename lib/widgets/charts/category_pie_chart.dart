import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../core/testing/test_mode.dart';
import '../../utils/categories.dart';
import '../../utils/format.dart';

class CategoryPieChart extends StatelessWidget {
  const CategoryPieChart({super.key, required this.expenseByCategory});

  final Map<String, double> expenseByCategory;

  @override
  Widget build(BuildContext context) {
    if (isWidgetTest()) {
      return SizedBox(
        height: 180,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Theme.of(
              context,
            ).colorScheme.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Center(child: Text('Chart')),
        ),
      );
    }

    if (expenseByCategory.isEmpty) {
      return const SizedBox(height: 180);
    }

    final sorted = expenseByCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final top = sorted.take(5).toList();
    final rest = sorted.skip(5);
    final otherSum = rest.fold<double>(0, (sum, e) => sum + e.value);
    if (otherSum > 0) {
      top.add(MapEntry('Other', otherSum));
    }

    final total = max(0.01, top.fold<double>(0, (sum, e) => sum + e.value));
    final sections = <PieChartSectionData>[];
    for (final e in top) {
      final cat = categoryForName(e.key);
      final percent = (e.value / total).clamp(0.0, 1.0);
      sections.add(
        PieChartSectionData(
          value: e.value,
          color: cat.color,
          radius: 54,
          title: percent >= 0.12 ? '${(percent * 100).round()}%' : '',
          titleStyle: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: 12,
          ),
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 180,
            child: PieChart(
              PieChartData(
                sections: sections,
                sectionsSpace: 2,
                centerSpaceRadius: 28,
                startDegreeOffset: -90,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final e in top)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: _LegendRow(
                    color: categoryForName(e.key).color,
                    label: e.key,
                    value: formatCompactCurrency(e.value),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.color,
    required this.label,
    required this.value,
  });

  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          height: 10,
          width: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
