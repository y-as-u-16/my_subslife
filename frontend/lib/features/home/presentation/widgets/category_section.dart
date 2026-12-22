import 'package:flutter/material.dart';
import 'package:subslife/core/format/amount_format.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/empty_card.dart';
import 'package:subslife/core/widgets/neumorphic_container.dart';
import 'package:subslife/core/widgets/section_heading.dart';
import 'package:subslife/core/widgets/tinted_icon.dart';
import 'package:subslife/features/expense/presentation/expense_style.dart';
import 'package:subslife/features/home/presentation/home_view_model.dart';

class CategorySection extends StatelessWidget {
  const CategorySection({required this.categories, super.key});

  final List<CategoryShare> categories;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SectionHeading('カテゴリ別'),
      const SizedBox(height: 16),
      if (categories.isEmpty)
        const EmptyCard(
          icon: Icons.pie_chart_outline,
          message: '支出を記録してみましょう',
          iconColor: AppColors.textSecondary,
          iconBackground: AppColors.surfaceVariant,
        )
      else
        NeumorphicCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              for (final share in categories)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _CategoryRow(share),
                ),
            ],
          ),
        ),
    ],
  );
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow(this.share);

  final CategoryShare share;

  @override
  Widget build(BuildContext context) {
    final category = share.category;
    return Column(
      children: [
        Row(
          children: [
            TintedIcon(
              icon: category.icon,
              color: category.color,
              boxSize: 38,
              iconSize: 18,
              borderRadius: 12,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                category.displayName,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Text(
              '${(share.ratio * 100).toStringAsFixed(0)}%',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: category.color,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              formatYen(share.amount),
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        NeumorphicProgressBar(
          progress: share.ratio,
          height: 8,
          progressColor: category.color,
        ),
      ],
    );
  }
}
