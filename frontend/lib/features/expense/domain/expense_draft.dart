import 'package:subslife/features/expense/domain/expense_entry.dart';

/// フォームの入力内容。id と作成日時は Repository が付ける。
class ExpenseDraft {
  const ExpenseDraft({
    required this.amount,
    required this.category,
    required this.description,
    required this.date,
  });

  final double amount;
  final ExpenseCategory category;
  final String description;
  final DateTime date;
}
