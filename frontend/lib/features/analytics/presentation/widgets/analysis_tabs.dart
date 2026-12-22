import 'package:flutter/material.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/neumorphic_container.dart';
import 'package:subslife/features/analytics/presentation/analytics_view_model.dart';

class AnalysisTabs extends StatelessWidget {
  const AnalysisTabs({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final AnalyticsTab selected;
  final ValueChanged<AnalyticsTab> onSelected;

  @override
  Widget build(BuildContext context) => NeumorphicContainer(
    padding: const EdgeInsets.all(6),
    borderRadius: 20,
    type: NeumorphicType.concave,
    child: Row(
      children: [
        for (final tab in AnalyticsTab.values)
          Expanded(
            child: _Tab(
              label: switch (tab) {
                AnalyticsTab.subscription => 'サブスク分析',
                AnalyticsTab.expense => '支出分析',
              },
              isSelected: tab == selected,
              onTap: () => onSelected(tab),
            ),
          ),
      ],
    ),
  );
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        gradient: isSelected ? AppColors.primaryGradient : null,
        borderRadius: BorderRadius.circular(16),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Center(
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.textSecondary,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ),
  );
}
