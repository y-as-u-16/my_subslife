import 'package:flutter/material.dart';
import 'package:subslife/core/format/amount_format.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/empty_card.dart';
import 'package:subslife/core/widgets/neumorphic_container.dart';
import 'package:subslife/core/widgets/section_heading.dart';
import 'package:subslife/core/widgets/tinted_icon.dart';
import 'package:subslife/features/home/presentation/home_view_model.dart';
import 'package:subslife/features/subscription/presentation/subscription_style.dart';

class ScheduleSection extends StatelessWidget {
  const ScheduleSection({
    required this.payments,
    required this.totalCount,
    super.key,
  });

  final List<UpcomingPayment> payments;

  /// [payments] に入りきらない分も含めた件数。
  final int totalCount;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const SectionHeading('今週の予定'),
          Text(
            '$totalCount件',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
      const SizedBox(height: 16),
      if (payments.isEmpty)
        const EmptyCard(
          icon: Icons.check_circle_outline,
          message: '今週の支払予定はありません',
          iconColor: AppColors.success,
          iconBackground: AppColors.successContainer,
        )
      else
        for (final payment in payments)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _PaymentCard(payment),
          ),
    ],
  );
}

class _PaymentCard extends StatelessWidget {
  const _PaymentCard(this.payment);

  final UpcomingPayment payment;

  @override
  Widget build(BuildContext context) {
    final subscription = payment.subscription;
    final color = subscription.category.color;

    return NeumorphicCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          TintedIcon(
            icon: Icons.calendar_today_outlined,
            color: color,
            boxSize: 48,
            iconSize: 20,
            borderRadius: 14,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subscription.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                _DaysUntilBadge(payment.daysUntil),
              ],
            ),
          ),
          Text(
            formatYen(subscription.price),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _DaysUntilBadge extends StatelessWidget {
  const _DaysUntilBadge(this.daysUntil);

  final int daysUntil;

  @override
  Widget build(BuildContext context) {
    final isToday = daysUntil == 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isToday ? AppColors.errorContainer : AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        isToday ? '今日' : '$daysUntil日後',
        style: TextStyle(
          fontSize: 12,
          color: isToday ? AppColors.error : AppColors.textSecondary,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
