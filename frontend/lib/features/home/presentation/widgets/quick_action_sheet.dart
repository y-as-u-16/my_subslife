import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/neumorphic_container.dart';
import 'package:subslife/core/widgets/sheet_handle.dart';
import 'package:subslife/core/widgets/tinted_icon.dart';

/// サブスクと支出のどちらを追加するかを選ぶ。
class QuickActionSheet extends StatelessWidget {
  const QuickActionSheet({
    required this.onAddSubscription,
    required this.onAddExpense,
    super.key,
  });

  final VoidCallback onAddSubscription;
  final VoidCallback onAddExpense;

  @override
  Widget build(BuildContext context) => BackdropFilter(
    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
    child: Container(
      height: 320,
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          const SheetHandle(),
          const SizedBox(height: 28),
          const Text(
            '新規追加',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 32),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _ActionButton(
                  icon: Icons.subscriptions_outlined,
                  label: 'サブスク',
                  color: AppColors.primary,
                  onTap: onAddSubscription,
                ),
                const SizedBox(width: 24),
                _ActionButton(
                  icon: Icons.receipt_long_outlined,
                  label: '支出',
                  color: AppColors.accent,
                  onTap: onAddExpense,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// 押すとシートを閉じてから [onTap] を呼ぶ。
class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => NeumorphicButton(
    onPressed: () {
      Navigator.pop(context);
      onTap();
    },
    width: 130,
    height: 130,
    borderRadius: 28,
    padding: EdgeInsets.zero,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        TintedIcon(
          icon: icon,
          color: color,
          boxSize: 64,
          iconSize: 32,
          borderRadius: 16,
        ),
        const SizedBox(height: 12),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}
