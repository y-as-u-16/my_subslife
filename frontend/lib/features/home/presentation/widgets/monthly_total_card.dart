import 'package:flutter/material.dart';
import 'package:subslife/core/format/amount_format.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/neumorphic_container.dart';
import 'package:subslife/core/widgets/tinted_icon.dart';
import 'package:subslife/features/home/presentation/home_view_model.dart';

/// 今月の合計と、予算をどれだけ使ったか。
class MonthlyTotalCard extends StatelessWidget {
  const MonthlyTotalCard({
    required this.total,
    required this.monthlyBudget,
    required this.budgetProgress,
    required this.budgetStatus,
    required this.subscriptionCount,
    required this.expenseCount,
    super.key,
  });

  final double total;
  final double monthlyBudget;
  final double budgetProgress;
  final BudgetStatus budgetStatus;
  final int subscriptionCount;
  final int expenseCount;

  @override
  Widget build(BuildContext context) => NeumorphicContainer(
    padding: const EdgeInsets.all(28),
    borderRadius: 28,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              '今月の合計支出',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            _BudgetStatusBadge(budgetStatus),
          ],
        ),
        const SizedBox(height: 16),
        _buildTotal(),
        const SizedBox(height: 24),
        _buildProgress(),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: _MiniStat(
                value: '$subscriptionCount',
                label: 'サブスク',
                icon: Icons.subscriptions_outlined,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _MiniStat(
                value: '$expenseCount',
                label: '支出記録',
                icon: Icons.receipt_outlined,
                color: AppColors.accent,
              ),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _buildTotal() => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      const Text(
        '¥',
        style: TextStyle(
          color: AppColors.primary,
          fontSize: 24,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(width: 4),
      Text(
        formatAmount(total),
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 48,
          fontWeight: FontWeight.w800,
          letterSpacing: -2,
          height: 1,
        ),
      ),
    ],
  );

  Widget _buildProgress() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '予算の ${(budgetProgress * 100).round()}%',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            '/ ${formatYen(monthlyBudget)}',
            style: const TextStyle(color: AppColors.textTertiary, fontSize: 13),
          ),
        ],
      ),
      const SizedBox(height: 12),
      NeumorphicProgressBar(
        progress: budgetProgress,
        height: 10,
        progressColor: switch (budgetStatus) {
          BudgetStatus.exceeded => AppColors.error,
          BudgetStatus.warning => AppColors.warning,
          BudgetStatus.good => AppColors.primary,
        },
      ),
    ],
  );
}

class _BudgetStatusBadge extends StatelessWidget {
  const _BudgetStatusBadge(this.status);

  final BudgetStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color, background) = switch (status) {
      BudgetStatus.exceeded => (
        '予算超過',
        AppColors.error,
        AppColors.errorContainer,
      ),
      BudgetStatus.warning => (
        '注意',
        AppColors.warning,
        AppColors.warningContainer,
      ),
      BudgetStatus.good => (
        '順調',
        AppColors.success,
        AppColors.successContainer,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
  });

  final String value;
  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => NeumorphicContainer(
    padding: const EdgeInsets.all(16),
    borderRadius: 16,
    type: NeumorphicType.flat,
    child: Row(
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
              value,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
