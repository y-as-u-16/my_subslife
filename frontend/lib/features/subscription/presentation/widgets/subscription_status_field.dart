import 'package:flutter/material.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';

class SubscriptionStatusField extends StatelessWidget {
  const SubscriptionStatusField({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final SubscriptionStatus selected;
  final ValueChanged<SubscriptionStatus> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: SubscriptionStatus.values.map((status) {
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: status != SubscriptionStatus.values.last ? 12 : 0,
            ),
            child: _StatusChip(
              status: status,
              isSelected: status == selected,
              onTap: () => onSelected(status),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.status,
    required this.isSelected,
    required this.onTap,
  });

  final SubscriptionStatus status;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (color, icon) = switch (status) {
      SubscriptionStatus.active => (
        AppColors.success,
        Icons.check_circle_rounded,
      ),
      SubscriptionStatus.cancelled => (
        AppColors.textTertiary,
        Icons.cancel_rounded,
      ),
      SubscriptionStatus.trial => (AppColors.accent, Icons.access_time_rounded),
    };

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          boxShadow: isSelected
              ? AppColors.neumorphicPressed
              : AppColors.neumorphicSoft,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: isSelected ? Colors.white : color),
              const SizedBox(width: 4),
              Text(
                status.displayName,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
