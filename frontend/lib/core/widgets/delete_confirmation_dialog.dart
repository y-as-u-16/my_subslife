import 'package:flutter/material.dart';
import 'package:subslife/core/theme/app_colors.dart';

/// 削除してよいかを尋ねる。「削除」を選んだときだけ true を返す。
Future<bool> confirmDelete(
  BuildContext context, {
  required String message,
  Color backgroundColor = AppColors.surface,
  double borderRadius = 20,
  FontWeight? deleteFontWeight = FontWeight.w600,
}) async {
  final isConfirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      title: const Text(
        '削除確認',
        style: TextStyle(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
      content: Text(
        message,
        style: const TextStyle(color: AppColors.textSecondary),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text(
            'キャンセル',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(
            '削除',
            style: TextStyle(
              color: AppColors.error,
              fontWeight: deleteFontWeight,
            ),
          ),
        ),
      ],
    ),
  );
  return isConfirmed ?? false;
}
