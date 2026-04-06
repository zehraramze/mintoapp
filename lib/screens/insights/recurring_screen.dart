import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/finance_controller.dart';
import '../../utils/categories.dart';
import '../../utils/format.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/section_header.dart';

class RecurringScreen extends StatelessWidget {
  const RecurringScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final finance = context.watch<FinanceController>();
    final patterns = finance.recurringPatterns();

    return Scaffold(
      appBar: AppBar(title: const Text('Recurring')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          children: [
            SectionHeader(
              title: 'Detected patterns',
              subtitle: 'Mock “smart insight” based on repeated expenses.',
            ),
            const SizedBox(height: 12),
            if (patterns.isEmpty)
              const EmptyState(
                title: 'No patterns yet',
                subtitle: 'Add a few repeated transactions to see recurring signals.',
                icon: Icons.autorenew,
              )
            else
              Card(
                child: Column(
                  children: [
                    for (var i = 0; i < patterns.length; i++) ...[
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        leading: Container(
                          height: 44,
                          width: 44,
                          decoration: BoxDecoration(
                            color: categoryForName(patterns[i].category).color.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            categoryForName(patterns[i].category).icon,
                            color: categoryForName(patterns[i].category).color,
                          ),
                        ),
                        title: Text(
                          patterns[i].label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900),
                        ),
                        subtitle: Text(
                          '${patterns[i].category} • ${patterns[i].count} times',
                          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                        trailing: Text(
                          formatCompactCurrency(patterns[i].averageAmount),
                          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900),
                        ),
                      ),
                      if (i != patterns.length - 1)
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

