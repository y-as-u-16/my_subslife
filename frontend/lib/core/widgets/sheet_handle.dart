import 'package:flutter/material.dart';
import 'package:subslife/core/theme/app_colors.dart';

/// 下から出るシートの上端に付ける、つまみ。
class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: 48,
    height: 5,
    decoration: BoxDecoration(
      color: AppColors.textTertiary,
      borderRadius: BorderRadius.circular(3),
    ),
  );
}
