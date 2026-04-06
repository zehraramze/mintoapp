import 'package:flutter/material.dart';

import '../utils/categories.dart';
import '../utils/format.dart';

class CategoryBudgetRow extends StatelessWidget {
  const CategoryBudgetRow({
    super.key,
    required this.category,
    required this.spent,
    required this.limit,
    required this.onTap,
  });

  final String category;
  final double spent;
  final double? limit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final meta = categoryForName(category);
    final hasLimit = (limit ?? 0) > 0;
    final progress = hasLimit ? (spent / (limit ?? 1)).clamp(0.0, 1.2) : 0.0;
    final over = hasLimit && spent > (limit ?? 0);

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              height: 42,
              width: 42,
              decoration: BoxDecoration(
                color: meta.color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(meta.icon, color: meta.color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    meta.name,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: hasLimit ? progress.clamp(0.0, 1.0) : null,
                      minHeight: 8,
                      backgroundColor:
                          theme.colorScheme.primary.withValues(alpha: 0.10),
                      color: over ? theme.colorScheme.error : meta.color,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    hasLimit
                        ? '${formatCompactCurrency(spent)} / ${formatCompactCurrency(limit ?? 0)}'
                        : '${formatCompactCurrency(spent)} spent • Tap to set limit',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            if (over)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: theme.colorScheme.error.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Over',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.error,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              )
            else
              Icon(Icons.chevron_right, color: theme.colorScheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

