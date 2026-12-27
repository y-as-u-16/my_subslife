import 'package:flutter/material.dart';
import 'package:subslife/core/l10n/l10n.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/theme/app_layout.dart';

/// 読み書きに失敗したときの案内。
class ErrorView extends StatelessWidget {
  const ErrorView({required this.message, required this.onRetry, super.key});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.gutter + 8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 48,
            color: context.colors.danger,
          ),
          const SizedBox(height: 16),
          Text(context.l10n.commonErrorTitle, style: text.titleMedium),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center, style: text.bodySmall),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: onRetry,
            child: Text(context.l10n.commonRetry),
          ),
        ],
      ),
    );
  }
}
