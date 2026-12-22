import 'package:flutter/material.dart';
import 'package:subslife/core/theme/app_colors.dart';

/// 画面の中の区切りに付ける見出し。
class SectionHeading extends StatelessWidget {
  const SectionHeading(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Text(
    title,
    style: const TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w700,
      color: AppColors.textPrimary,
    ),
  );
}
