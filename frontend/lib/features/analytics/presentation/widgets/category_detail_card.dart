import 'package:flutter/material.dart';
import 'package:subslife/core/format/amount_format.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/neumorphic_container.dart';
import 'package:subslife/core/widgets/tinted_icon.dart';
import 'package:subslife/features/analytics/presentation/category_amount.dart';

class CategoryDetailCard extends StatelessWidget {
  const CategoryDetailCard({
    required this.item,
    required this.ratio,
    super.key,
  });

  final CategoryAmount item;

  /// 全カテゴリの合計に占める割合（0〜1）。
  final double ratio;

  @override
  Widget build(BuildContext context) => NeumorphicCard(
    padding: const EdgeInsets.all(16),
    child: Row(
      children: [
        TintedIcon(
          icon: item.icon,
          color: item.color,
          boxSize: 44,
          iconSize: 20,
          borderRadius: 12,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    item.label,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    formatYen(item.amount),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: item.color,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _RatioBar(ratio: ratio, color: item.color),
              const SizedBox(height: 4),
              Text(
                '${(ratio * 100).toStringAsFixed(1)}%',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _RatioBar extends StatelessWidget {
  const _RatioBar({required this.ratio, required this.color});

  static const _height = 6.0;
  static const _borderRadius = BorderRadius.all(Radius.circular(3));

  final double ratio;
  final Color color;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Container(
        height: _height,
        decoration: const BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: _borderRadius,
        ),
      ),
      FractionallySizedBox(
        widthFactor: ratio,
        child: Container(
          height: _height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color, color.withValues(alpha: 0.7)],
            ),
            borderRadius: _borderRadius,
          ),
        ),
      ),
    ],
  );
}
