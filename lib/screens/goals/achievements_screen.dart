import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/finance_controller.dart';
import '../../utils/format.dart';
import '../../widgets/section_header.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final finance = context.watch<FinanceController>();
    final streak = finance.noSpendStreakDays();
    final progress = finance.savingsProgress;

    final badges = <_Badge>[
      _Badge(
        title: 'First steps',
        subtitle: 'Add your first transaction',
        unlocked: finance.transactions.isNotEmpty,
        icon: Icons.emoji_events,
      ),
      _Badge(
        title: '3-day streak',
        subtitle: 'No-spend streak of 3 days',
        unlocked: streak >= 3,
        icon: Icons.local_fire_department,
      ),
      _Badge(
        title: '7-day streak',
        subtitle: 'No-spend streak of 7 days',
        unlocked: streak >= 7,
        icon: Icons.whatshot,
      ),
      _Badge(
        title: 'Goal halfway',
        subtitle: 'Reach 50% of your monthly savings goal',
        unlocked: progress >= 0.5,
        icon: Icons.flag,
      ),
      _Badge(
        title: 'Goal achieved',
        subtitle: 'Reach 100% of your monthly savings goal',
        unlocked: progress >= 1,
        icon: Icons.check_circle,
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Achievements')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          children: [
            SectionHeader(
              title: 'Progress',
              subtitle: 'Small wins add up.',
              trailing: Text(
                '${(progress * 100).round()}%',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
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
                      'Monthly savings',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(value: progress, minHeight: 10),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${formatCompactCurrency(finance.netSavingsForMonth(DateTime.now()).clamp(0, double.infinity).toDouble())} of ${formatCompactCurrency(finance.goal.targetAmount)}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            SectionHeader(title: 'Badges', subtitle: 'Unlocked as you use the app.'),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  for (var i = 0; i < badges.length; i++) ...[
                    _BadgeRow(badge: badges[i]),
                    if (i != badges.length - 1)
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

class _Badge {
  const _Badge({
    required this.title,
    required this.subtitle,
    required this.unlocked,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final bool unlocked;
  final IconData icon;
}

class _BadgeRow extends StatelessWidget {
  const _BadgeRow({required this.badge});

  final _Badge badge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = badge.unlocked ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      leading: Container(
        height: 44,
        width: 44,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(badge.icon, color: color),
      ),
      title: Text(
        badge.title,
        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900),
      ),
      subtitle: Text(
        badge.subtitle,
        style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
      ),
      trailing: Icon(
        badge.unlocked ? Icons.check_circle : Icons.lock_outline,
        color: badge.unlocked ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

