import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/detail_sheet.dart';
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
  Widget build(BuildContext context) {
    // シートを閉じてから、選んだ操作に進む。
    void choose(VoidCallback action) {
      Navigator.pop(context);
      action();
    }

    return DetailSheet(
      icon: expense.category.icon,
      title: expense.description,
      amount: expense.amount,
      details: [
        ('カテゴリ', expense.category.displayName),
        ('日時', DateFormat('yyyy年M月d日 HH:mm').format(expense.date)),
      ],
      footer: Row(
        spacing: 12,
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => choose(onDelete),
              style: OutlinedButton.styleFrom(
                foregroundColor: context.colors.danger,
              ),
              child: const Text('削除'),
            ),
          ),
          Expanded(
            child: FilledButton(
              onPressed: () => choose(onEdit),
              child: const Text('編集'),
            ),
          ),
        ],
      ),
    );
  }
}
