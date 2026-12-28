import 'package:subslife/core/money/money.dart';
import 'package:subslife/core/presentation/view_model.dart';
import 'package:subslife/core/time/clock.dart';
import 'package:subslife/core/time/date_only.dart';
import 'package:subslife/core/time/day_changes.dart';
import 'package:subslife/features/calendar/presentation/calendar_event.dart';
import 'package:subslife/features/currency/domain/currency_repository.dart';
import 'package:subslife/features/currency/domain/money_converter.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/features/expense/domain/expense_repository.dart';
import 'package:subslife/features/expense/domain/expense_summary.dart';
import 'package:subslife/features/subscription/domain/billing_schedule.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';
import 'package:subslife/features/subscription/domain/subscription_repository.dart';
import 'package:subslife/features/subscription/domain/subscription_summary.dart';

class CalendarViewModel extends ViewModel {
  CalendarViewModel({
    required SubscriptionRepository subscriptions,
    required ExpenseRepository expenses,
    required CurrencyRepository currency,
    required Clock clock,
    required DayChanges dayChanges,
  }) : _subscriptions = subscriptions,
       _expenses = expenses,
       _currency = currency,
       _clock = clock,
       _focusedDay = clock(),
       _selectedDay = clock() {
    listenTo(subscriptions.changes);
    listenTo(expenses.changes);
    listenTo(currency.changes);
    listenTo(dayChanges.stream);
  }

  /// カレンダーで開ける範囲。
  static final firstDay = DateTime(2020);

  /// 開いたまま年が変わっても先を見られるよう、今年から決める。
  DateTime get lastDay => DateTime(_clock().year + _yearsAhead, 12, 31);

  static const _yearsAhead = 5;

  final SubscriptionRepository _subscriptions;
  final ExpenseRepository _expenses;
  final CurrencyRepository _currency;
  final Clock _clock;

  DateTime _focusedDay;
  DateTime _selectedDay;

  bool get isLoading =>
      _subscriptions.snapshot.isLoading || _expenses.snapshot.isLoading;

  bool get isLoadFailed =>
      _subscriptions.snapshot.isLoadFailed || _expenses.snapshot.isLoadFailed;

  DateTime get today => _clock();

  DateTime get focusedDay => _focusedDay;

  DateTime get selectedDay => _selectedDay;

  List<CalendarEvent> get selectedEvents => eventsOn(_selectedDay);

  int get monthlyPaymentCount =>
      _monthlyBillings.length + _monthlyExpenses.length;

  MoneyTotal get monthlyPaymentTotal => _currency.converter.total([
    for (final billing in _monthlyBillings) billing.amount,
    _moneyOf(_monthlyExpenses.totalAmount),
  ]);

  List<CalendarEvent> eventsOn(DateTime day) => [
    for (final item in _subscriptions.snapshot.items.active)
      if (item.isBilledOn(day)) _billingOf(item, day.dateOnly),
    for (final item in _expenses.snapshot.items)
      if (item.date.isSameDate(day))
        ExpenseEvent(item, amount: _moneyOf(item.amount)),
  ]..sort((a, b) => a.date.compareTo(b.date));

  void selectDay(DateTime day, {required DateTime focusedDay}) {
    if (_selectedDay.isSameDate(day)) return;
    _select(day, focusedDay: focusedDay);
  }

  void selectToday() => _select(_clock(), focusedDay: _clock());

  bool get canShowPreviousMonth => !_previousMonth.isBefore(firstDay);

  bool get canShowNextMonth => _nextMonth.isBefore(lastDay);

  void showPreviousMonth() => showMonth(_previousMonth);

  void showNextMonth() => showMonth(_nextMonth);

  void showMonth(DateTime day) {
    _focusedDay = day;
    notifyListeners();
  }

  Future<void> retry() =>
      Future.wait([_subscriptions.load(), _expenses.load()]);

  DateTime get _previousMonth =>
      DateTime(_focusedDay.year, _focusedDay.month - 1);

  DateTime get _nextMonth => DateTime(_focusedDay.year, _focusedDay.month + 1);

  void _select(DateTime day, {required DateTime focusedDay}) {
    _selectedDay = day;
    _focusedDay = focusedDay;
    notifyListeners();
  }

  /// 今月の引き落とし。支払い済みの日も、同じサブスクの 2 回目以降も含む。
  List<SubscriptionEvent> get _monthlyBillings {
    final now = _clock();
    return [
      for (final item in _subscriptions.snapshot.items.active)
        for (final date in item.billingDatesIn(now)) _billingOf(item, date),
    ];
  }

  SubscriptionEvent _billingOf(Subscription subscription, DateTime date) =>
      SubscriptionEvent(
        subscription,
        date: date,
        converted: _currency.converter.convertedOf(subscription.charge),
      );

  Money _moneyOf(double amount) => Money(amount, _currency.totalCurrency);

  List<ExpenseEntry> get _monthlyExpenses =>
      _expenses.snapshot.items.inMonth(_clock());
}
