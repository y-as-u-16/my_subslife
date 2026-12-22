import 'package:subslife/core/presentation/view_model.dart';
import 'package:subslife/core/repository/repository_snapshot.dart';
import 'package:subslife/core/time/clock.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/features/expense/domain/expense_repository.dart';
import 'package:subslife/features/expense/domain/expense_summary.dart';

class ExpenseListViewModel extends ViewModel {
  ExpenseListViewModel({
    required ExpenseRepository repository,
    required Clock clock,
  }) : _repository = repository,
       _clock = clock,
       _selectedMonth = clock() {
    listenTo(repository.changes);
  }

  final ExpenseRepository _repository;
  final Clock _clock;
  DateTime _selectedMonth;

  bool get isLoading => _repository.snapshot.isLoading;

  String? get errorMessage {
    final failure = _repository.snapshot.failure;
    if (failure == null) return null;
    final operation = switch (failure.operation) {
      RepositoryOperation.load => '支出データの読み込み',
      RepositoryOperation.add => '支出の追加',
      RepositoryOperation.update => '支出の更新',
      RepositoryOperation.delete => '支出の削除',
    };
    return '$operationに失敗しました: ${failure.cause}';
  }

  DateTime get selectedMonth => _selectedMonth;

  DateTime get lastSelectableDate => _clock().add(const Duration(days: 365));

  List<ExpenseEntry> get monthlyExpenses =>
      _repository.snapshot.items.inMonth(_selectedMonth);

  double get monthlyTotal => monthlyExpenses.totalAmount;

  int get subscriptionCount =>
      monthlyExpenses.where((item) => item.isSubscription).length;

  int get manualCount => monthlyExpenses.length - subscriptionCount;

  Future<void> load() => _repository.load();

  Future<void> retry() {
    _repository.clearFailure();
    return _repository.load();
  }

  void showPreviousMonth() =>
      _showMonth(_selectedMonth.year, _selectedMonth.month - 1);

  void showNextMonth() =>
      _showMonth(_selectedMonth.year, _selectedMonth.month + 1);

  void selectMonth(DateTime date) => _showMonth(date.year, date.month);

  Future<void> delete(ExpenseEntry expense) async {
    try {
      await _repository.delete(expense.id);
    } on Object {
      // 失敗は errorMessage で伝わるが、画面は「削除しました」とも表示する。
      // 組み替え前からの不具合で、直すのは別 Issue。
    }
  }

  void _showMonth(int year, int month) {
    _selectedMonth = DateTime(year, month);
    notifyListeners();
  }
}
