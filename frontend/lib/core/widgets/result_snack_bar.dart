import 'package:flutter/material.dart';
import 'package:subslife/core/theme/app_colors.dart';

/// 保存や削除の結果を、画面の下に浮かせて知らせる。
void showResult(
  BuildContext context,
  String message, {
  required bool isSuccess,
}) {
  final colors = context.colors;
  final foreground = isSuccess ? colors.onKey : colors.onDanger;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      backgroundColor: isSuccess ? colors.key : colors.danger,
      content: Row(
        children: [
          Icon(
            isSuccess ? Icons.check_rounded : Icons.error_outline_rounded,
            color: foreground,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(message, style: TextStyle(color: foreground)),
          ),
        ],
      ),
    ),
  );
}
