import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/core/repository/repository_snapshot.dart';
import 'package:subslife/features/expense/presentation/expense_list_view_model.dart';

import '../../../support/fake_repositories.dart';
import '../../../support/samples.dart';

void main() {
  late FakeExpenseRepository repository;
  late ExpenseListViewModel viewModel;

  setUp(() {
    repository = FakeExpenseRepository();
    viewModel = ExpenseListViewModel(
      repository: repository,
      clock: () => DateTime(2025, 1, 20),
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
    expect(viewModel.monthlyTotal, 300);
    expect(viewModel.subscriptionCount, 1);
    expect(viewModel.manualCount, 1);
    expect(viewModel.lastSelectableDate, DateTime(2026, 1, 20));
  });

  test('前後の月へ、年をまたいで動ける', () {
    viewModel.showPreviousMonth();
    expect(viewModel.selectedMonth, DateTime(2024, 12));
    expect(viewModel.monthlyTotal, 400);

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

  test('失敗した操作に合わせて文言を変える', () {
    String? messageOf(RepositoryOperation operation) {
      repository.emit(failure: RepositoryFailure(operation, '原因'));
      return viewModel.errorMessage;
    }

    expect(messageOf(RepositoryOperation.load), '支出データの読み込みに失敗しました: 原因');
    expect(messageOf(RepositoryOperation.add), '支出の追加に失敗しました: 原因');
    expect(messageOf(RepositoryOperation.update), '支出の更新に失敗しました: 原因');
    expect(messageOf(RepositoryOperation.delete), '支出の削除に失敗しました: 原因');
  });

  test('再試行すると、エラーを消してから読み直す', () async {
    repository.emit(
      failure: const RepositoryFailure(RepositoryOperation.load, '原因'),
    );

    await viewModel.retry();

    expect(viewModel.errorMessage, isNull);
    expect(repository.loadCount, 1);
  });

  test('削除は失敗しても例外を投げない', () async {
    await viewModel.delete(expense());
    expect(repository.deletedIds, ['exp-1']);

    repository.error = '書き込めない';
    await expectLater(viewModel.delete(expense(id: 'other')), completes);
    expect(repository.deletedIds, ['exp-1']);
  });

  test('読み込み中かどうかと読み込みは Repository に任せる', () async {
    await viewModel.load();
    expect(repository.loadCount, 1);

    repository.emit(isLoading: true);
    expect(viewModel.isLoading, isTrue);
  });
}
