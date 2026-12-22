import 'package:flutter/material.dart';
import 'package:subslife/core/format/amount_format.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/neumorphic_container.dart';
import 'package:subslife/core/widgets/summary_item.dart';
import 'package:subslife/core/widgets/total_amount.dart';

class TotalSummaryCard extends StatelessWidget {
  const TotalSummaryCard({
    required this.total,
    required this.subscriptionTotal,
    required this.expenseTotal,
    super.key,
  });

  final double total;
  final double subscriptionTotal;
  final double expenseTotal;

  @override
  Widget build(BuildContext context) => NeumorphicContainer(
    padding: const EdgeInsets.all(24),
    borderRadius: 24,
    child: Column(
      children: [
        const Text(
          '今月の総支出',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        TotalAmount(total),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            SummaryItem(
              label: 'サブスク',
              value: formatYen(subscriptionTotal),
              color: AppColors.primary,
              icon: Icons.subscriptions_outlined,
              valueFontSize: 16,
            ),
            Container(width: 1, height: 40, color: AppColors.border),
            SummaryItem(
              label: 'その他支出',
              value: formatYen(expenseTotal),
              color: AppColors.accent,
              icon: Icons.account_balance_wallet_outlined,
              valueFontSize: 16,
            ),
          ],
        ),
      ],
    ),
  );
}
