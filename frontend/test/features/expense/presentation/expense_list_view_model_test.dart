import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/core/time/day_changes.dart';
import 'package:subslife/features/expense/presentation/expense_list_view_model.dart';

import '../../../support/fake_repositories.dart';
import '../../../support/samples.dart';

void main() {
  late FakeExpenseRepository repository;
  late ExpenseListViewModel viewModel;
  late DateTime now;
  late DayChanges dayChanges;

  setUp(() {
    repository = FakeExpenseRepository();
    now = DateTime(2025, 1, 20);
    viewModel = ExpenseListViewModel(
      repository: repository,
      currency: FakeCurrencyRepository(),
      clock: () => now,
      dayChanges: dayChanges = DayChanges(() => now),
    );
    repository.emit(
      items: [
        expense(amount: 100),
        expense(id: 'sub', amount: 200, isSubscription: true),
        expense(id: 'december', amount: 400, date: DateTime(2024, 12, 10)),
      ],
    );
  });

  test('今月の支出を集計する', () {
    expect(viewModel.monthlyExpenses.map((item) => item.id), ['exp-1', 'sub']);
    expect(viewModel.monthlyTotal, yen(300));
    expect(viewModel.subscriptionCount, 1);
    expect(viewModel.manualCount, 1);
    expect(viewModel.lastSelectableDate, DateTime(2026, 1, 20));
  });

  test('前後の月へ、年をまたいで動ける', () {
    viewModel.showPreviousMonth();
    expect(viewModel.selectedMonth, DateTime(2024, 12));
    expect(viewModel.monthlyTotal, yen(400));

    viewModel
      ..showNextMonth()
      ..showNextMonth();
    expect(viewModel.selectedMonth, DateTime(2025, 2));
    expect(viewModel.monthlyExpenses, isEmpty);
  });

  test('選んだ日付の月を表示する', () {
    viewModel.selectMonth(DateTime(2024, 12, 31));

    expect(viewModel.selectedMonth, DateTime(2024, 12));
  });

  test('選べる日付の範囲は、表示中の月まで広がる', () {
    expect(viewModel.firstSelectableDate, DateTime(2020));

    viewModel.selectMonth(DateTime(2019, 3));
    expect(viewModel.firstSelectableDate, DateTime(2019, 3));

    viewModel.selectMonth(DateTime(2027, 5));
    expect(viewModel.lastSelectableDate, DateTime(2027, 5));
  });

  test('先に選んだ月が今月になったら、その次の月へもついていく', () {
    viewModel.showNextMonth();
    now = DateTime(2025, 2);
    dayChanges.check();
    expect(viewModel.selectedMonth, DateTime(2025, 2));

    now = DateTime(2025, 3);
    dayChanges.check();
    expect(viewModel.selectedMonth, DateTime(2025, 3));
  });

  test('読み込みの失敗を知らせる', () {
    expect(viewModel.isLoadFailed, isFalse);

    repository.emit(isLoadFailed: true);

    expect(viewModel.isLoadFailed, isTrue);
  });

  test('削除できなければ例外を投げる', () async {
    await viewModel.delete(expense());
    expect(repository.deletedIds, ['exp-1']);

    repository.error = '書き込めない';
    await expectLater(viewModel.delete(expense()), throwsException);
    expect(repository.deletedIds, ['exp-1']);
  });

  test('読み込み中かどうかと読み込みは Repository に任せる', () async {
    await viewModel.load();
    expect(repository.loadCount, 1);

    repository.emit(isLoading: true);
    expect(viewModel.isLoading, isTrue);
  });
}
