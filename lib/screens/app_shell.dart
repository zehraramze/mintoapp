import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/responsive/breakpoints.dart';
import '../core/widgets/pressable.dart';
import '../routing/app_routes.dart';
import '../state/auth_controller.dart';
import '../state/theme_controller.dart';
import 'goals_screen.dart';
import 'home_screen.dart';
import 'insights_screen.dart';
import 'transaction_form_sheet.dart';
import 'transactions_screen.dart';

/// Main authenticated shell with bottom navigation and global actions.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final isTablet = Breakpoints.isTablet(context);
    final destinations = const [
      NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
      NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: 'Transactions'),
      NavigationDestination(icon: Icon(Icons.flag_outlined), selectedIcon: Icon(Icons.flag), label: 'Goals'),
      NavigationDestination(icon: Icon(Icons.insights_outlined), selectedIcon: Icon(Icons.insights), label: 'Insights'),
    ];

    final body = IndexedStack(
      index: _index,
      children: const [
        HomeScreen(),
        TransactionsScreen(),
        GoalsScreen(),
        InsightsScreen(),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Minto'),
        actions: [
          IconButton(
            onPressed: () => context.read<ThemeController>().toggleLightDark(),
            icon: const Icon(Icons.contrast),
            tooltip: 'Toggle theme',
          ),
          IconButton(
            onPressed: () async {
              await context.read<AuthController>().logout();
              if (!context.mounted) return;
              Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
            },
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SafeArea(
        child: isTablet
            ? Row(
                children: [
                  NavigationRail(
                    selectedIndex: _index,
                    onDestinationSelected: (i) => setState(() => _index = i),
                    labelType: NavigationRailLabelType.all,
                    destinations: destinations
                        .map(
                          (d) => NavigationRailDestination(
                            icon: d.icon,
                            selectedIcon: d.selectedIcon,
                            label: Text(d.label),
                          ),
                        )
                        .toList(),
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(child: body),
                ],
              )
            : body,
      ),
      floatingActionButton: Pressable(
        borderRadius: BorderRadius.circular(999),
        onTap: () async {
          await showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            useSafeArea: true,
            showDragHandle: true,
            builder: (_) => const TransactionFormSheet(),
          );
        },
        child: FloatingActionButton.extended(
          onPressed: null,
          icon: const Icon(Icons.add),
          label: const Text('Add'),
        ),
      ),
      bottomNavigationBar: isTablet
          ? null
          : NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              destinations: destinations,
            ),
    );
  }
}

