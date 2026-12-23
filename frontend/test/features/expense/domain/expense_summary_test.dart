import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/features/expense/domain/expense_summary.dart';

import '../../../support/samples.dart';

void main() {
  test('月別の支出は、その月の 1 日 0 時から末日の終わりまでを数える', () {
    final items = [
      expense(id: 'a', date: DateTime(2025, 1, 31)),
      expense(id: 'b', date: DateTime(2025, 1, 31, 23, 59, 59, 999)),
      expense(id: 'c', date: DateTime(2025, 2)),
      expense(id: 'd', date: DateTime(2025, 2, 28, 23, 59, 59, 999)),
      expense(id: 'e', date: DateTime(2025, 3)),
    ];

    final ids = items.inMonth(DateTime(2025, 2, 14)).map((item) => item.id);

    expect(ids, ['c', 'd']);
  });

  test('カテゴリ別の合計は、最初に現れた順に並ぶ', () {
    final items = [
      expense(amount: 100, category: ExpenseCategory.medical),
      expense(amount: 200),
      expense(amount: 300, category: ExpenseCategory.medical),
    ];

    expect(items.amountByCategory.entries.map((e) => (e.key, e.value)), [
      (ExpenseCategory.medical, 400),
      (ExpenseCategory.food, 200),
    ]);
    expect(items.totalAmount, 600);
  });

  test('支出が無ければ、合計は 0 でカテゴリは空', () {
    expect(<ExpenseEntry>[].totalAmount, 0);
    expect(<ExpenseEntry>[].amountByCategory, isEmpty);
  });
}
