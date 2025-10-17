import 'package:flutter/material.dart';

import '../../domain/entities/category.dart' as domain;

class CategoryChips extends StatelessWidget {
  const CategoryChips({super.key, required this.categories, this.onTap});

  final List<domain.Category> categories;
  final void Function(domain.Category category)? onTap;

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
          return InkWell(
            onTap: onTap == null ? null : () => onTap!(c),
            child: Chip(label: Text(c.name)),
          );
        },
      ),
    );
  }
}
