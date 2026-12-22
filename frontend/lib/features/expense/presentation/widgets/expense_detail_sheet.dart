import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:subslife/core/format/amount_format.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/detail_sheet.dart';
import 'package:subslife/core/widgets/neumorphic_container.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/features/expense/presentation/expense_style.dart';

class ExpenseDetailSheet extends StatelessWidget {
  const ExpenseDetailSheet({
    required this.expense,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final ExpenseEntry expense;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => DetailSheet(
    icon: expense.category.icon,
    color: expense.category.color,
    title: expense.description,
    amount: formatYen(expense.amount),
    details: [
      ('カテゴリ', expense.category.displayName),
      ('日時', DateFormat('yyyy/M/d HH:mm').format(expense.date)),
    ],
    footer: Row(
      children: [
        Expanded(
          child: _ActionButton(
            label: '編集',
            color: AppColors.textPrimary,
            onPressed: onEdit,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ActionButton(
            label: '削除',
            color: AppColors.error,
            onPressed: onDelete,
          ),
        ),
      ],
    ),
  );
}

/// 押すとシートを閉じてから [onPressed] を呼ぶ。
class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => NeumorphicButton(
    onPressed: () {
      Navigator.pop(context);
      onPressed();
    },
    child: Center(
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}
