import 'package:subslife/core/time/date_only.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';

extension ExpenseSummary on Iterable<ExpenseEntry> {
  List<ExpenseEntry> inMonth(DateTime month) =>
      where((item) => item.date.isSameMonth(month)).toList();

  double get totalAmount => fold(0, (sum, item) => sum + item.amount);

  /// 支出のあるカテゴリだけを、最初に現れた順で返す。
  Map<ExpenseCategory, double> get amountByCategory {
    final amounts = <ExpenseCategory, double>{};
    for (final item in this) {
      amounts[item.category] = (amounts[item.category] ?? 0) + item.amount;
    }
    return amounts;
  }
}
