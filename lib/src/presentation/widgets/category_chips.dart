import 'package:flutter/material.dart';

import '../../data/models/category.dart';

class CategoryChips extends StatelessWidget {
  const CategoryChips({super.key, required this.categories, this.onTap});

  final List<CategoryModel> categories;
  final void Function(CategoryModel category)? onTap;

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

