import 'package:flutter/material.dart';
import 'package:subslife/core/format/date_format.dart';
import 'package:subslife/core/l10n/l10n.dart';
import 'package:subslife/core/money/money.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/detail_sheet.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/features/expense/presentation/expense_labels.dart';
import 'package:subslife/features/expense/presentation/expense_style.dart';

class ExpenseDetailSheet extends StatelessWidget {
  const ExpenseDetailSheet({
    required this.expense,
    required this.amount,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final ExpenseEntry expense;
  final Money amount;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    // シートを閉じてから、選んだ操作に進む。
    void choose(VoidCallback action) {
      Navigator.pop(context);
      action();
    }

    return DetailSheet(
      icon: expense.category.icon,
      title: expense.description,
      amount: amount,
      details: [
        (l10n.commonCategory, expense.category.label(l10n)),
        (
          l10n.expenseFormDateTime,
          l10n.dateTimeLabel(
            expense.date,
            is24HourDevice: MediaQuery.alwaysUse24HourFormatOf(context),
          ),
        ),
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
              child: Text(l10n.commonDelete),
            ),
          ),
          Expanded(
            child: FilledButton(
              onPressed: () => choose(onEdit),
              child: Text(l10n.commonEdit),
            ),
          ),
        ],
      ),
    );
  }
}
