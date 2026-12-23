import 'package:flutter/material.dart';
import 'package:subslife/core/format/amount_format.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/stat_card.dart';

class SubscriptionStats extends StatelessWidget {
  const SubscriptionStats({
    required this.yearlyTotal,
    required this.cancelledCount,
    required this.upcomingCount,
    super.key,
  });

  final double yearlyTotal;
  final int cancelledCount;
  final int upcomingCount;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: StatCard(
          icon: Icons.trending_up_outlined,
          title: '年額合計',
          value: formatYen(yearlyTotal),
          color: AppColors.accent,
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: StatCard(
          icon: Icons.pause_circle_outlined,
          title: '解約済み',
          value: '$cancelledCount件',
          color: AppColors.textSecondary,
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: StatCard(
          icon: Icons.schedule_outlined,
          title: '今週支払い',
          value: '$upcomingCount件',
          color: AppColors.warning,
        ),
      ),
    ],
  );
}
