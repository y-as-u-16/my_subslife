import 'package:subslife/core/money/money.dart';
import 'package:subslife/core/presentation/view_model.dart';
import 'package:subslife/core/time/clock.dart';
import 'package:subslife/core/time/date_only.dart';
import 'package:subslife/core/time/day_changes.dart';
import 'package:subslife/features/currency/domain/currency_repository.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/features/expense/domain/expense_repository.dart';
import 'package:subslife/features/expense/domain/expense_summary.dart';

class ExpenseListViewModel extends ViewModel {
  ExpenseListViewModel({
    required ExpenseRepository repository,
    required CurrencyRepository currency,
    required Clock clock,
    required DayChanges dayChanges,
  }) : _repository = repository,
       _currency = currency,
       _clock = clock {
    listenTo(repository.changes);
    listenTo(currency.changes);
    listenTo(dayChanges.stream, onChange: _followCurrentMonth);
  }

  static final _firstSelectableDate = DateTime(2020);

  final ExpenseRepository _repository;
  final CurrencyRepository _currency;
  final Clock _clock;

  /// 自分で選んだ月。null なら今月を出し、月が変わればついていく。
  DateTime? _pickedMonth;

  bool get isLoading => _repository.snapshot.isLoading;

  bool get isLoadFailed => _repository.snapshot.isLoadFailed;

  DateTime get selectedMonth {
    final now = _clock();
    return _pickedMonth ?? DateTime(now.year, now.month);
  }

  /// 矢印ではいくらでも先へ移れるので、表示中の月も選べる範囲に入れる。
  DateTime get firstSelectableDate =>
      selectedMonth.isBefore(_firstSelectableDate)
      ? selectedMonth
      : _firstSelectableDate;

  DateTime get lastSelectableDate {
    final yearAhead = _clock().add(const Duration(days: 365));
    return selectedMonth.isAfter(yearAhead) ? selectedMonth : yearAhead;
  }

  List<ExpenseEntry> get monthlyExpenses =>
      _repository.snapshot.items.inMonth(selectedMonth);

  Money get monthlyTotal => _moneyOf(monthlyExpenses.totalAmount);

  Money amountOf(ExpenseEntry expense) => _moneyOf(expense.amount);

  int get subscriptionCount =>
      monthlyExpenses.where((item) => item.isSubscription).length;

  int get manualCount => monthlyExpenses.length - subscriptionCount;

  Future<void> load() => _repository.load();

  void showPreviousMonth() =>
      _showMonth(selectedMonth.year, selectedMonth.month - 1);

  void showNextMonth() =>
      _showMonth(selectedMonth.year, selectedMonth.month + 1);

  void selectMonth(DateTime date) => _showMonth(date.year, date.month);

  /// 削除できなければ例外を投げる。
  Future<void> delete(ExpenseEntry expense) => _repository.delete(expense.id);

  Money _moneyOf(double amount) => Money(amount, _currency.totalCurrency);

  void _showMonth(int year, int month) {
    _pickedMonth = DateTime(year, month);
    _followCurrentMonth();
    notifyListeners();
  }

  void _followCurrentMonth() {
    if (_pickedMonth?.isSameMonth(_clock()) ?? false) _pickedMonth = null;
  }
}
