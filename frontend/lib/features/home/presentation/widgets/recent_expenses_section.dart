import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:subslife/core/format/amount_format.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/empty_card.dart';
import 'package:subslife/core/widgets/neumorphic_container.dart';
import 'package:subslife/core/widgets/section_heading.dart';
import 'package:subslife/core/widgets/tinted_icon.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/features/expense/presentation/expense_style.dart';

class RecentExpensesSection extends StatelessWidget {
  const RecentExpensesSection({required this.expenses, super.key});

  final List<ExpenseEntry> expenses;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SectionHeading('最近のアクティビティ'),
      const SizedBox(height: 16),
      if (expenses.isEmpty)
        const EmptyCard(icon: Icons.add_circle_outline, message: '支出を記録してみましょう')
      else
        NeumorphicCard(
          padding: EdgeInsets.zero,
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: expenses.length,
            separatorBuilder: (_, _) => Divider(
              height: 1,
              color: AppColors.border.withValues(alpha: 0.5),
              indent: 72,
            ),
            itemBuilder: (_, index) => _ExpenseRow(expenses[index]),
          ),
        ),
    ],
  );
}

class _ExpenseRow extends StatelessWidget {
  const _ExpenseRow(this.expense);

  final ExpenseEntry expense;

  @override
  Widget build(BuildContext context) {
    final category = expense.category;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          TintedIcon(
            icon: category.icon,
            color: category.color,
            boxSize: 44,
            iconSize: 20,
            borderRadius: 12,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  expense.description,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  DateFormat('M/d (E)', 'ja').format(expense.date),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            formatYen(expense.amount),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: category.color,
            ),
          ),
        ],
      ),
    );
  }
}
