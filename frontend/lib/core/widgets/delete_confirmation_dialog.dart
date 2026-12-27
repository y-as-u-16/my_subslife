import 'package:flutter/material.dart';
import 'package:subslife/core/l10n/l10n.dart';
import 'package:subslife/core/theme/app_colors.dart';

/// 削除してよいかを尋ねる。削除を選んだときだけ true を返す。
Future<bool> confirmDelete(
  BuildContext context, {
  required String message,
}) async {
  final isConfirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(context.l10n.commonDeleteTitle),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(context.l10n.commonCancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: TextButton.styleFrom(foregroundColor: context.colors.danger),
          child: Text(context.l10n.commonDelete),
        ),
      ],
    ),
  );
  return isConfirmed ?? false;
}
