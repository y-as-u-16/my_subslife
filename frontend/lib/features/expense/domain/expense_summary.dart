import 'package:subslife/features/expense/domain/expense_entry.dart';

extension ExpenseSummary on Iterable<ExpenseEntry> {
  /// 前月末日の 0 時より後の支出も含まれる。
  ///
  /// 組み替え前からの動きをそのまま残しているもので、直すのは別 Issue。
  List<ExpenseEntry> inMonth(DateTime month) {
    final firstDay = DateTime(month.year, month.month);
    final lastDay = DateTime(month.year, month.month + 1, 0);
    final from = firstDay.subtract(const Duration(days: 1));
    final until = lastDay.add(const Duration(days: 1));
    return where(
      (item) => item.date.isAfter(from) && item.date.isBefore(until),
    ).toList();
  }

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
