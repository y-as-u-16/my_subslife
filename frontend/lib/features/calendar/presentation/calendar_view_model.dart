import 'package:subslife/core/presentation/view_model.dart';
import 'package:subslife/core/time/clock.dart';
import 'package:subslife/core/time/date_only.dart';
import 'package:subslife/features/calendar/presentation/calendar_event.dart';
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
    required Clock clock,
  }) : _subscriptions = subscriptions,
       _expenses = expenses,
       _clock = clock,
       _focusedDay = clock(),
       _selectedDay = clock() {
    _selectedEvents = eventsOn(_selectedDay);
    listenTo(subscriptions.changes);
    listenTo(expenses.changes);
  }

  /// カレンダーで開ける範囲。
  static final firstDay = DateTime(2020);
  static final lastDay = DateTime(2030, 12, 31);

  final SubscriptionRepository _subscriptions;
  final ExpenseRepository _expenses;
  final Clock _clock;

  DateTime _focusedDay;
  DateTime _selectedDay;

  // 日付を選んだときと再試行のあとにだけ作り直す。データが変わっても追従しないのは
  // 既知の不具合で、直すまで動きを変えない。
  List<CalendarEvent> _selectedEvents = const [];

  bool get isLoading =>
      _subscriptions.snapshot.isLoading || _expenses.snapshot.isLoading;

  bool get isLoadFailed =>
      _subscriptions.snapshot.isLoadFailed || _expenses.snapshot.isLoadFailed;

  DateTime get today => _clock();

  DateTime get focusedDay => _focusedDay;

  DateTime get selectedDay => _selectedDay;

  List<CalendarEvent> get selectedEvents => _selectedEvents;

  int get monthlyPaymentCount =>
      _monthlySubscriptions.length + _monthlyExpenses.length;

  double get monthlyPaymentTotal =>
      _monthlySubscriptions.fold(0.0, (sum, item) => sum + item.price) +
      _monthlyExpenses.totalAmount;

  List<CalendarEvent> eventsOn(DateTime day) => [
    for (final item in _subscriptions.snapshot.items.active)
      if (item.isBilledOn(day)) SubscriptionEvent(item, date: day),
    for (final item in _expenses.snapshot.items)
      if (item.date.isSameDate(day)) ExpenseEvent(item),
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

  Future<void> retry() async {
    await Future.wait([_subscriptions.load(), _expenses.load()]);
    _selectedEvents = eventsOn(_selectedDay);
    notifyListeners();
  }

  DateTime get _previousMonth =>
      DateTime(_focusedDay.year, _focusedDay.month - 1);

  DateTime get _nextMonth => DateTime(_focusedDay.year, _focusedDay.month + 1);

  void _select(DateTime day, {required DateTime focusedDay}) {
    _selectedDay = day;
    _focusedDay = focusedDay;
    _selectedEvents = eventsOn(day);
    notifyListeners();
  }

  List<Subscription> get _monthlySubscriptions {
    final now = _clock();
    final thisMonth = DateTime(now.year, now.month);
    final nextMonth = DateTime(now.year, now.month + 1);
    return _subscriptions.snapshot.items.active
        .where(
          (item) =>
              item.nextBillingDate.isAfter(thisMonth) &&
              item.nextBillingDate.isBefore(nextMonth),
        )
        .toList();
  }

  List<ExpenseEntry> get _monthlyExpenses =>
      _expenses.snapshot.items.inMonth(_clock());
}
