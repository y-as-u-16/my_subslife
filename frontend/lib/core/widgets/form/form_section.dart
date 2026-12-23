import 'package:flutter/material.dart';
import 'package:subslife/core/theme/app_colors.dart';

/// フォームの 1 項目。見出しの下に入力欄を置く。
class FormSection extends StatelessWidget {
  const FormSection({required this.title, required this.child, super.key});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
        ),
      ),
      const SizedBox(height: 8),
      child,
    ],
  );
}
