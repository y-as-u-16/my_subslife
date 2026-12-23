import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:subslife/core/format/amount_format.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/neumorphic_container.dart';
import 'package:subslife/core/widgets/tinted_icon.dart';

class CalendarSummaryCard extends StatelessWidget {
  const CalendarSummaryCard({
    required this.paymentCount,
    required this.paymentTotal,
    required this.selectedDay,
    super.key,
  });

  final int paymentCount;
  final double paymentTotal;
  final DateTime selectedDay;

  @override
  Widget build(BuildContext context) => NeumorphicContainer(
    padding: const EdgeInsets.all(20),
    borderRadius: 24,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _SummaryColumn(
          label: '今月の支払い',
          value: '$paymentCount件',
          color: AppColors.primary,
          icon: Icons.receipt_long_outlined,
        ),
        Container(width: 1, height: 40, color: AppColors.border),
        _SummaryColumn(
          label: '今月の金額',
          value: formatYen(paymentTotal),
          color: AppColors.accent,
          icon: Icons.payments_outlined,
        ),
        Container(width: 1, height: 40, color: AppColors.border),
        _SummaryColumn(
          label: '選択日',
          value: DateFormat('M/d').format(selectedDay),
          color: AppColors.secondary,
          icon: Icons.calendar_today_outlined,
        ),
      ],
    ),
  );
}

class _SummaryColumn extends StatelessWidget {
  const _SummaryColumn({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final String value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TintedIcon(
          icon: icon,
          color: color,
          boxSize: 34,
          iconSize: 18,
          borderRadius: 10,
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
