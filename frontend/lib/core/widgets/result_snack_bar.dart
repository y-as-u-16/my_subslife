import 'package:flutter/material.dart';
import 'package:subslife/core/theme/app_colors.dart';

/// 保存や削除の結果を、画面の下に浮かせて知らせる。
SnackBar resultSnackBar(
  String message, {
  required bool isSuccess,
  double borderRadius = 12,
}) => SnackBar(
  content: Text(message),
  backgroundColor: isSuccess ? AppColors.success : AppColors.error,
  behavior: SnackBarBehavior.floating,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(borderRadius),
  ),
);
