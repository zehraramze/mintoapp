import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../core/testing/test_mode.dart';

class WeeklyBarChart extends StatelessWidget {
  const WeeklyBarChart({
    super.key,
    required this.values,
  });

  final List<double> values;

  @override
  Widget build(BuildContext context) {
    if (isWidgetTest()) {
      return SizedBox(
        height: 160,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Center(child: Text('Chart')),
        ),
      );
    }

    final theme = Theme.of(context);
    final maxY = max<double>(1, values.fold<double>(0, (m, v) => max(m, v)));

    return SizedBox(
      height: 160,
      child: BarChart(
        BarChartData(
          maxY: maxY * 1.15,
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          titlesData: const FlTitlesData(show: false),
          barTouchData: BarTouchData(enabled: true),
          barGroups: List.generate(values.length, (i) {
            final y = values[i];
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: y,
                  width: 14,
                  borderRadius: BorderRadius.circular(8),
                  color: theme.colorScheme.primary,
                  backDrawRodData: BackgroundBarChartRodData(
                    show: true,
                    toY: maxY * 1.15,
                    color: theme.colorScheme.primary.withValues(alpha: 0.10),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
