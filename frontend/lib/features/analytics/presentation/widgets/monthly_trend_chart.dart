import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:subslife/core/format/amount_format.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/neumorphic_container.dart';
import 'package:subslife/features/analytics/presentation/analytics_view_model.dart';

/// 月ごとの支出の棒グラフ。[trend] は 1 件以上あること。
class MonthlyTrendChart extends StatelessWidget {
  const MonthlyTrendChart({required this.trend, super.key});

  static const _headroom = 1.2;
  static const _gridLines = 4;

  final List<MonthlyAmount> trend;

  @override
  Widget build(BuildContext context) {
    final maxAmount = trend.map((item) => item.amount).reduce(max);
    return NeumorphicContainer(
      padding: const EdgeInsets.all(24),
      borderRadius: 24,
      child: SizedBox(
        height: 200,
        child: BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            maxY: maxAmount * _headroom,
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                getTooltipColor: (_) => AppColors.surface,
                getTooltipItem: (group, _, rod, _) =>
                    _tooltip(group.x, rod.toY),
              ),
            ),
            titlesData: _titles,
            borderData: FlBorderData(show: false),
            gridData: FlGridData(
              drawVerticalLine: false,
              horizontalInterval: maxAmount / _gridLines,
              getDrawingHorizontalLine: (_) =>
                  const FlLine(color: AppColors.border, strokeWidth: 1),
            ),
            barGroups: [
              for (final (index, item) in trend.indexed)
                BarChartGroupData(
                  x: index,
                  barRods: [
                    BarChartRodData(
                      toY: item.amount,
                      gradient: AppColors.primaryGradient,
                      width: 20,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(8),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _monthLabel(int index) => DateFormat('M月').format(trend[index].month);

  BarTooltipItem _tooltip(int index, double amount) => BarTooltipItem(
    '${_monthLabel(index)}\n${formatYen(amount)}',
    const TextStyle(
      color: AppColors.textPrimary,
      fontWeight: FontWeight.w600,
      fontSize: 12,
    ),
  );

  FlTitlesData get _titles => FlTitlesData(
    rightTitles: const AxisTitles(),
    topTitles: const AxisTitles(),
    bottomTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        getTitlesWidget: (value, _) => _bottomTitle(value.toInt()),
      ),
    ),
    leftTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        reservedSize: 50,
        getTitlesWidget: (value, _) => Text(
          '¥${(value / 1000).toStringAsFixed(0)}K',
          style: const TextStyle(
            color: AppColors.textTertiary,
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    ),
  );

  Widget _bottomTitle(int index) {
    if (index < 0 || index >= trend.length) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        _monthLabel(index),
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
