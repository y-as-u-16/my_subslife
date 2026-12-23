import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:subslife/core/format/amount_format.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/theme/reduced_motion.dart';
import 'package:subslife/core/widgets/section_card.dart';
import 'package:subslife/features/analytics/presentation/analytics_view_model.dart';

/// 月ごとの支出の棒グラフ。[trend] は 1 件以上あること。
class MonthlyTrendChart extends StatelessWidget {
  const MonthlyTrendChart({required this.trend, super.key});

  static const _maxGridLines = 4;
  static const _maxTextScale = 1.3;
  static final _axisFormat = NumberFormat.compact(locale: 'ja');

  final List<MonthlyAmount> trend;

  @override
  Widget build(BuildContext context) => SectionCard(
    children: [
      Semantics(
        label: [
          for (final (index, item) in trend.indexed)
            '${_monthLabel(index)} ${formatYen(item.amount)}',
        ].join('、'),
        excludeSemantics: true,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 20, 16, 12),
          child: SizedBox(
            height: 210,
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: _maxTextScale,
              child: Builder(builder: _buildChart),
            ),
          ),
        ),
      ),
    ],
  );

  Widget _buildChart(BuildContext context) {
    final colors = context.colors;
    final text = Theme.of(context).textTheme;
    final maxAmount = trend.map((item) => item.amount).reduce(max);
    final interval = _roundInterval(maxAmount);
    return BarChart(
      duration: context.reducesMotion
          ? Duration.zero
          : const Duration(milliseconds: 150),
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: max(1, (maxAmount / interval).ceil()) * interval,
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            getTooltipColor: (_) => colors.text,
            getTooltipItem: (group, _, rod, _) => BarTooltipItem(
              '${_monthLabel(group.x)}\n${formatYen(rod.toY)}',
              (text.labelLarge ?? const TextStyle()).copyWith(
                color: colors.surface,
              ),
            ),
          ),
        ),
        titlesData: _titles(text.bodySmall, interval),
        borderData: FlBorderData(show: false),
        gridData: FlGridData(
          drawVerticalLine: false,
          horizontalInterval: interval,
          getDrawingHorizontalLine: (_) =>
              FlLine(color: colors.line, strokeWidth: 1),
        ),
        barGroups: [
          for (final (index, item) in trend.indexed)
            BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: item.amount,
                  color: colors.key,
                  width: 22,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(4),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  /// 目盛りが 1万・2万・5万 のような切りのよい値になる間隔。
  static double _roundInterval(double maxAmount) {
    if (maxAmount <= 0) return 1;
    final rough = maxAmount / _maxGridLines;
    final digit = pow(10, (log(rough) / ln10).floor()).toDouble();
    return [1, 2, 5, 10]
        .map((step) => step * digit)
        .firstWhere((step) => step >= rough, orElse: () => 10 * digit);
  }

  String _monthLabel(int index) => DateFormat('M月').format(trend[index].month);

  FlTitlesData _titles(TextStyle? style, double interval) => FlTitlesData(
    rightTitles: const AxisTitles(),
    topTitles: const AxisTitles(),
    bottomTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        reservedSize: 30,
        getTitlesWidget: (value, meta) => SideTitleWidget(
          meta: meta,
          child: Text(_monthLabel(value.toInt()), style: style),
        ),
      ),
    ),
    leftTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        interval: interval,
        reservedSize: 52,
        getTitlesWidget: (value, meta) => SideTitleWidget(
          meta: meta,
          child: Text(_axisFormat.format(value.round()), style: style),
        ),
      ),
    ),
  );
}
