import 'package:flutter/material.dart';
import 'package:subslife/core/theme/app_colors.dart';

/// カードの中に添える、カテゴリ名の小さな札。
class CategoryLabel extends StatelessWidget {
  const CategoryLabel(this.name, {super.key});

  final String name;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: AppColors.surfaceVariant,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      name,
      style: const TextStyle(
        fontSize: 11,
        color: AppColors.textSecondary,
        fontWeight: FontWeight.w500,
      ),
    ),
  );
}
