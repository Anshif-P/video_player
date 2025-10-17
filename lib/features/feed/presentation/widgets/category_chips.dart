import 'package:flutter/material.dart';

import '../../domain/entities/category.dart' as domain;

class CategoryChips extends StatelessWidget {
  const CategoryChips({
    super.key,
    required this.categories,
    this.onToggle,
    this.selectedIds = const <int>{},
  });

  final List<domain.Category> categories;
  final void Function(int id)? onToggle;
  final Set<int> selectedIds;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final c = categories[i];
          final selected = selectedIds.contains(c.id);
          return FilterChip(
            label: Text(c.name),
            selected: selected,
            onSelected: (_) => onToggle?.call(c.id),
          );
        },
      ),
    );
  }
}
