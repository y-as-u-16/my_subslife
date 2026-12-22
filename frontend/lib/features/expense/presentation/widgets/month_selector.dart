import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/neumorphic_container.dart';

/// 左右のボタンで月を 1 つずつ動かす。
class MonthSelector extends StatelessWidget {
  const MonthSelector({
    required this.month,
    required this.onPrevious,
    required this.onNext,
    super.key,
  });

  final DateTime month;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      NeumorphicIconButton(
        icon: Icons.chevron_left,
        size: 44,
        onPressed: onPrevious,
      ),
      Column(
        children: [
          Text(
            DateFormat('yyyy年').format(month),
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            DateFormat('M月').format(month),
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 28,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
      NeumorphicIconButton(
        icon: Icons.chevron_right,
        size: 44,
        onPressed: onNext,
      ),
    ],
  );
}
