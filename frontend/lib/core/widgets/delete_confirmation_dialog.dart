import 'package:flutter/material.dart';
import 'package:subslife/core/theme/app_colors.dart';

/// 削除してよいかを尋ねる。「削除」を選んだときだけ true を返す。
Future<bool> confirmDelete(
  BuildContext context, {
  required String message,
}) async {
  final isConfirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('削除確認'),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('キャンセル'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: TextButton.styleFrom(foregroundColor: context.colors.danger),
          child: const Text('削除'),
        ),
      ],
    ),
  );
  return isConfirmed ?? false;
}
