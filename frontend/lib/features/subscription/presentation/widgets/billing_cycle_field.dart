import 'package:flutter/material.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';

class BillingCycleField extends StatelessWidget {
  const BillingCycleField({
    required this.selected,
    required this.onSelected,
    required this.customDaysField,
    super.key,
  });

  final BillingCycle selected;
  final ValueChanged<BillingCycle> onSelected;

  /// 「カスタム」を選んだときだけ、下に開く。
  final Widget customDaysField;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: BillingCycle.values.map((cycle) {
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: cycle != BillingCycle.values.last ? 12 : 0,
                ),
                child: _CycleChip(
                  label: cycle.displayName,
                  isSelected: cycle == selected,
                  onTap: () => onSelected(cycle),
                ),
              ),
            );
          }).toList(),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          child: selected == BillingCycle.custom
              ? Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: customDaysField,
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _CycleChip extends StatelessWidget {
  const _CycleChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          boxShadow: isSelected
              ? AppColors.neumorphicPressed
              : AppColors.neumorphicSoft,
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
