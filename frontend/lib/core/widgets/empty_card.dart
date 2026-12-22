import 'package:flutter/material.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/neumorphic_container.dart';

/// 一覧やグラフに出すものが無いときの案内。
class EmptyCard extends StatelessWidget {
  const EmptyCard({
    required this.icon,
    required this.message,
    this.iconColor = AppColors.primary,
    this.iconBackground = AppColors.primaryContainer,
    this.borderRadius = 20,
    super.key,
  });

  final IconData icon;
  final String message;
  final Color iconColor;
  final Color iconBackground;
  final double borderRadius;

  @override
  Widget build(BuildContext context) => NeumorphicContainer(
    padding: const EdgeInsets.all(32),
    borderRadius: borderRadius,
    type: NeumorphicType.concave,
    child: Center(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: iconBackground,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 32),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    ),
  );
}
