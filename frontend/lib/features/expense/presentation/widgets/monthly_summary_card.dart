import 'package:flutter/material.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/neumorphic_container.dart';
import 'package:subslife/core/widgets/summary_item.dart';
import 'package:subslife/core/widgets/total_amount.dart';

class MonthlySummaryCard extends StatelessWidget {
  const MonthlySummaryCard({
    required this.monthSelector,
    required this.total,
    required this.subscriptionCount,
    required this.manualCount,
    super.key,
  });

  final Widget monthSelector;
  final double total;
  final int subscriptionCount;
  final int manualCount;

  @override
  Widget build(BuildContext context) => NeumorphicContainer(
    padding: const EdgeInsets.all(24),
    borderRadius: 24,
    child: Column(
      children: [
        monthSelector,
        const SizedBox(height: 24),
        TotalAmount(total),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            SummaryItem(
              label: 'サブスク',
              value: '$subscriptionCount件',
              color: AppColors.primary,
              icon: Icons.subscriptions_outlined,
            ),
            Container(width: 1, height: 40, color: AppColors.border),
            SummaryItem(
              label: '手入力',
              value: '$manualCount件',
              color: AppColors.accent,
              icon: Icons.edit_outlined,
            ),
          ],
        ),
      ],
    ),
  );
}
