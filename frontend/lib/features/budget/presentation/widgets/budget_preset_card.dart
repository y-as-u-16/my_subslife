import 'package:flutter/material.dart';
import 'package:subslife/core/format/amount_format.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/features/budget/presentation/widgets/budget_panel.dart';

class BudgetPresetCard extends StatelessWidget {
  const BudgetPresetCard({
    required this.monthlyBudget,
    required this.onSelected,
    super.key,
  });

  static const _presets = [
    (label: '節約志向', amount: 50000.0, icon: Icons.savings_outlined),
    (label: 'バランス型', amount: 100000.0, icon: Icons.balance_outlined),
    (label: '余裕あり', amount: 150000.0, icon: Icons.trending_up_outlined),
    (label: 'プレミアム', amount: 200000.0, icon: Icons.star_outlined),
  ];

  final double monthlyBudget;
  final ValueChanged<double> onSelected;

  @override
  Widget build(BuildContext context) => BudgetPanel(
    delay: 400,
    color: AppColors.accent,
    lightColor: AppColors.accentLight,
    icon: Icons.auto_awesome_outlined,
    title: 'クイック設定',
    subtitle: 'よく使われる予算額',
    child: Padding(
      padding: const EdgeInsets.only(top: 20),
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.5,
        children: [
          for (final preset in _presets)
            _PresetTile(
              label: preset.label,
              amount: preset.amount,
              icon: preset.icon,
              isSelected: preset.amount == monthlyBudget,
              onTap: () => onSelected(preset.amount),
            ),
        ],
      ),
    ),
  );
}

class _PresetTile extends StatelessWidget {
  const _PresetTile({
    required this.label,
    required this.amount,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final double amount;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.accent.withValues(alpha: 0.15)
              : Colors.white.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? AppColors.accent
                : AppColors.accent.withValues(alpha: 0.1),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: isSelected
                    ? AppColors.accent
                    : AppColors.accent.withValues(alpha: 0.7),
                size: 24,
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: isSelected
                      ? AppColors.accent
                      : theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                formatYen(amount),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isSelected
                      ? AppColors.accent
                      : theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
