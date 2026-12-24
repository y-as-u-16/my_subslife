import 'package:subslife/core/presentation/view_model.dart';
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

  bool get isLoadFailed => _repository.snapshot.isLoadFailed;

  DateTime get selectedMonth => _selectedMonth;

  DateTime get lastSelectableDate => _clock().add(const Duration(days: 365));

  List<ExpenseEntry> get monthlyExpenses =>
      _repository.snapshot.items.inMonth(_selectedMonth);

  double get monthlyTotal => monthlyExpenses.totalAmount;

  int get subscriptionCount =>
      monthlyExpenses.where((item) => item.isSubscription).length;

  int get manualCount => monthlyExpenses.length - subscriptionCount;

  Future<void> load() => _repository.load();

  void showPreviousMonth() =>
      _showMonth(_selectedMonth.year, _selectedMonth.month - 1);

  void showNextMonth() =>
      _showMonth(_selectedMonth.year, _selectedMonth.month + 1);

  void selectMonth(DateTime date) => _showMonth(date.year, date.month);

  /// 削除できなければ例外を投げる。
  Future<void> delete(ExpenseEntry expense) => _repository.delete(expense.id);

  void _showMonth(int year, int month) {
    _selectedMonth = DateTime(year, month);
    notifyListeners();
  }
}
