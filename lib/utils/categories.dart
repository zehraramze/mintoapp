import 'package:flutter/material.dart';

class FinanceCategory {
  /// Metadata for a finance category.
  const FinanceCategory({
    required this.name,
    required this.icon,
    required this.color,
    required this.imageUrl,
  });

  final String name;
  final IconData icon;
  final Color color;
  final String imageUrl;
}

const financeCategories = <FinanceCategory>[
  FinanceCategory(
    name: 'Groceries',
    icon: Icons.local_grocery_store,
    color: Color(0xFF16A34A),
    imageUrl:
        'https://images.unsplash.com/photo-1542838132-92c53300491e?auto=format&fit=crop&w=1200&q=60',
  ),
  FinanceCategory(
    name: 'Dining',
    icon: Icons.restaurant,
    color: Color(0xFFEA580C),
    imageUrl:
        'https://images.unsplash.com/photo-1541544181051-e46601b11a02?auto=format&fit=crop&w=1200&q=60',
  ),
  FinanceCategory(
    name: 'Transport',
    icon: Icons.directions_transit,
    color: Color(0xFF2563EB),
    imageUrl:
        'https://images.unsplash.com/photo-1506012787146-f92b2d7d6d96?auto=format&fit=crop&w=1200&q=60',
  ),
  FinanceCategory(
    name: 'Shopping',
    icon: Icons.shopping_bag,
    color: Color(0xFFDB2777),
    imageUrl:
        'https://images.unsplash.com/photo-1542291026-7eec264c27ff?auto=format&fit=crop&w=1200&q=60',
  ),
  FinanceCategory(
    name: 'Rent',
    icon: Icons.home,
    color: Color(0xFF0EA5E9),
    imageUrl:
        'https://images.unsplash.com/photo-1560518883-ce09059eeffa?auto=format&fit=crop&w=1200&q=60',
  ),
  FinanceCategory(
    name: 'Utilities',
    icon: Icons.bolt,
    color: Color(0xFFF59E0B),
    imageUrl:
        'https://images.unsplash.com/photo-1537996194471-e657df975ab4?auto=format&fit=crop&w=1200&q=60',
  ),
  FinanceCategory(
    name: 'Entertainment',
    icon: Icons.movie,
    color: Color(0xFF7C3AED),
    imageUrl:
        'https://images.unsplash.com/photo-1489599849927-2ee91cede3ba?auto=format&fit=crop&w=1200&q=60',
  ),
  FinanceCategory(
    name: 'Health',
    icon: Icons.favorite,
    color: Color(0xFFEF4444),
    imageUrl:
        'https://images.unsplash.com/photo-1584036561566-baf8f5f1b144?auto=format&fit=crop&w=1200&q=60',
  ),
  FinanceCategory(
    name: 'Salary',
    icon: Icons.work,
    color: Color(0xFF059669),
    imageUrl:
        'https://images.unsplash.com/photo-1450101499163-c8848c66ca85?auto=format&fit=crop&w=1200&q=60',
  ),
  FinanceCategory(
    name: 'Freelance',
    icon: Icons.laptop_mac,
    color: Color(0xFF10B981),
    imageUrl:
        'https://images.unsplash.com/photo-1521737604893-d14cc237f11d?auto=format&fit=crop&w=1200&q=60',
  ),
  FinanceCategory(
    name: 'Other',
    icon: Icons.category,
    color: Color(0xFF64748B),
    imageUrl:
        'https://images.unsplash.com/photo-1526304640581-d334cdbbf45e?auto=format&fit=crop&w=1200&q=60',
  ),
];

/// Finds the best matching category metadata by [name].
FinanceCategory categoryForName(String name) {
  return financeCategories.firstWhere(
    (c) => c.name.toLowerCase() == name.toLowerCase(),
    orElse: () => financeCategories.last,
  );
}
