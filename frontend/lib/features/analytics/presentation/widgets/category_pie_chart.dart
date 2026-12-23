import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/neumorphic_container.dart';
import 'package:subslife/features/analytics/presentation/category_amount.dart';

class CategoryPieChart extends StatefulWidget {
  const CategoryPieChart({
    required this.amounts,
    required this.showsIcons,
    super.key,
  });

  final List<CategoryAmount> amounts;

  /// true ならアイコンを添え、割合は触れたときだけ出す。
  /// false なら割合を出したままにする。
  final bool showsIcons;

  @override
  State<CategoryPieChart> createState() => _CategoryPieChartState();
}

class _CategoryPieChartState extends State<CategoryPieChart> {
  static const _radius = 45.0;
  static const _touchedRadius = 55.0;

  int? _touchedIndex;

  void _handleTouch(FlTouchEvent event, PieTouchResponse? response) {
    setState(() {
      _touchedIndex = event.isInterestedForInteractions
          ? response?.touchedSection?.touchedSectionIndex
          : null;
    });
  }

  @override
  Widget build(BuildContext context) => NeumorphicContainer(
    padding: const EdgeInsets.all(24),
    borderRadius: 24,
    child: SizedBox(
      height: 240,
      child: PieChart(
        PieChartData(
          pieTouchData: widget.showsIcons
              ? PieTouchData(touchCallback: _handleTouch)
              : null,
          sectionsSpace: 3,
          centerSpaceRadius: 60,
          sections: [
            for (final (index, item) in widget.amounts.indexed)
              widget.showsIcons
                  ? _iconSection(item, isTouched: index == _touchedIndex)
                  : _ratioSection(item),
          ],
        ),
      ),
    ),
  );

  PieChartSectionData _iconSection(
    CategoryAmount item, {
    required bool isTouched,
  }) => PieChartSectionData(
    color: item.color,
    value: item.amount,
    title: isTouched ? _ratioLabel(item) : '',
    radius: isTouched ? _touchedRadius : _radius,
    titleStyle: const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w700,
      color: Colors.white,
    ),
    badgeWidget: isTouched ? null : _Badge(item),
    badgePositionPercentageOffset: 1.3,
  );

  PieChartSectionData _ratioSection(CategoryAmount item) => PieChartSectionData(
    color: item.color,
    value: item.amount,
    title: _ratioLabel(item),
    radius: _radius,
    titleStyle: const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w700,
      color: Colors.white,
    ),
  );

  String _ratioLabel(CategoryAmount item) =>
      '${(item.amount / widget.amounts.total * 100).toStringAsFixed(0)}%';
}

class _Badge extends StatelessWidget {
  const _Badge(this.item);

  final CategoryAmount item;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: AppColors.surface,
      shape: BoxShape.circle,
      boxShadow: AppColors.neumorphicSoft,
    ),
    child: Icon(item.icon, size: 16, color: item.color),
  );
}
