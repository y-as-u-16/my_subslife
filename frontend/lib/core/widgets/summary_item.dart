import 'package:flutter/material.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/tinted_icon.dart';

/// アイコンの右に、項目名と値を 2 段で並べる。
class SummaryItem extends StatelessWidget {
  const SummaryItem({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
    this.valueFontSize = 18,
    super.key,
  });

  final String label;
  final String value;
  final Color color;
  final IconData icon;
  final double valueFontSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        TintedIcon(
          icon: icon,
          color: color,
          boxSize: 40,
          iconSize: 20,
          borderRadius: 12,
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: valueFontSize,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
