import 'package:flutter/material.dart';
import 'package:subslife/core/format/amount_format.dart';
import 'package:subslife/core/theme/app_colors.dart';

/// 集計カードの真ん中に出す、大きな合計金額。
class TotalAmount extends StatelessWidget {
  const TotalAmount(this.amount, {super.key});

  final double amount;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      const Text(
        '¥',
        style: TextStyle(
          color: AppColors.accent,
          fontSize: 24,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(width: 4),
      Text(
        formatAmount(amount),
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 42,
          fontWeight: FontWeight.w800,
          letterSpacing: -2,
          height: 1,
        ),
      ),
    ],
  );
}
