import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/money_transaction.dart';
import '../state/finance_controller.dart';
import '../utils/categories.dart';
import '../widgets/empty_state.dart';
import '../widgets/staggered_list_item.dart';
import '../widgets/transaction_tile.dart';
import 'transaction_form_sheet.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  String _query = '';
  TransactionType? _type;
  String? _category;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<FinanceController>();
    final theme = Theme.of(context);

    final filtered = controller.transactions.where((t) {
      if (_type != null && t.type != _type) return false;
      if (_category != null && t.category.toLowerCase() != _category!.toLowerCase()) return false;
      if (_query.trim().isEmpty) return true;
      final q = _query.toLowerCase();
      return t.note.toLowerCase().contains(q) || t.category.toLowerCase().contains(q);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Transactions', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
              const SizedBox(height: 10),
              TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: const InputDecoration(
                  hintText: 'Search by note or category',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    FilterChip(
                      selected: _type == TransactionType.expense,
                      label: const Text('Expenses'),
                      onSelected: (v) => setState(() => _type = v ? TransactionType.expense : null),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      selected: _type == TransactionType.income,
                      label: const Text('Income'),
                      onSelected: (v) => setState(() => _type = v ? TransactionType.income : null),
                    ),
                    const SizedBox(width: 8),
                    for (final c in financeCategories.take(8)) ...[
                      FilterChip(
                        selected: _category?.toLowerCase() == c.name.toLowerCase(),
                        label: Text(c.name),
                        onSelected: (v) => setState(() => _category = v ? c.name : null),
                      ),
                      const SizedBox(width: 8),
                    ],
                    if (_type != null || _category != null || _query.trim().isNotEmpty)
                      TextButton.icon(
                        onPressed: () => setState(() {
                          _query = '';
                          _type = null;
                          _category = null;
                        }),
                        icon: const Icon(Icons.clear),
                        label: const Text('Clear'),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? const EmptyState(
                  title: 'No matching entries',
                  subtitle: 'Try changing filters or add a new transaction.',
                  icon: Icons.search_off,
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 110),
                  itemBuilder: (context, index) {
                    final t = filtered[index];
                    return StaggeredListItem(
                      index: index,
                      child: Dismissible(
                        key: ValueKey(t.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          decoration: BoxDecoration(
                            color: const Color(0xFFB42318).withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(Icons.delete, color: Color(0xFFB42318)),
                        ),
                        confirmDismiss: (_) async {
                          return await showDialog<bool>(
                                context: context,
                                builder: (_) => AlertDialog(
                                  title: const Text('Delete transaction?'),
                                  content: const Text('You can’t undo this after leaving the screen.'),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                                    FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
                                  ],
                                ),
                              ) ??
                              false;
                        },
                        onDismissed: (_) async {
                          await controller.deleteTransaction(t.id);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('Transaction deleted'),
                              action: SnackBarAction(
                                label: 'Undo',
                                onPressed: () async {
                                  await controller.addTransaction(t);
                                },
                              ),
                            ),
                          );
                        },
                        child: Card(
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
                        ),
                      ),
                    );
                  },
                  separatorBuilder: (context, index) => const SizedBox(height: 10),
                  itemCount: filtered.length,
                ),
        ),
      ],
    );
  }
}
