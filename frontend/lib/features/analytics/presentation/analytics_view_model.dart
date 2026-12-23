import 'dart:async';

import 'package:subslife/core/presentation/view_model.dart';
import 'package:subslife/core/time/clock.dart';
import 'package:subslife/core/time/day_changes.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/features/expense/domain/expense_repository.dart';
import 'package:subslife/features/expense/domain/expense_summary.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';
import 'package:subslife/features/subscription/domain/subscription_repository.dart';
import 'package:subslife/features/subscription/domain/subscription_summary.dart';

enum AnalyticsTab { subscription, expense }

class MonthlyAmount {
  const MonthlyAmount({required this.month, required this.amount});

  final DateTime month;
  final double amount;
}

class AnalyticsViewModel extends ViewModel {
  AnalyticsViewModel({
    required SubscriptionRepository subscriptions,
    required ExpenseRepository expenses,
    required Clock clock,
    required DayChanges dayChanges,
  }) : _subscriptions = subscriptions,
       _expenses = expenses,
       _clock = clock {
    listenTo(subscriptions.changes);
    listenTo(expenses.changes);
    listenTo(dayChanges.stream);
  }

  static const _trendMonths = 6;

  final SubscriptionRepository _subscriptions;
  final ExpenseRepository _expenses;
  final Clock _clock;
  AnalyticsTab _selectedTab = AnalyticsTab.subscription;

  bool get isLoading =>
      _subscriptions.snapshot.isLoading || _expenses.snapshot.isLoading;

  bool get isLoadFailed =>
      _subscriptions.snapshot.isLoadFailed || _expenses.snapshot.isLoadFailed;

  AnalyticsTab get selectedTab => _selectedTab;

  double get subscriptionTotal => _active.totalMonthlyPrice;

  double get expenseTotal => _monthlyExpenses.totalAmount;

  double get total => expenseTotal + subscriptionTotal;

  Map<SubscriptionCategory, double> get subscriptionAmounts =>
      _active.monthlyPriceByCategory;

  Map<ExpenseCategory, double> get expenseAmounts =>
      _monthlyExpenses.amountByCategory;

  /// 今月までの 6 か月のうち、支出のあった月を古い順に返す。
  List<MonthlyAmount> get monthlyTrend {
    final now = _clock();
    final trend = [
      for (var monthsAgo = _trendMonths - 1; monthsAgo >= 0; monthsAgo--)
        _amountOf(DateTime(now.year, now.month - monthsAgo)),
    ];
    return trend.where((item) => item.amount > 0).toList();
  }

  void selectTab(AnalyticsTab tab) {
    _selectedTab = tab;
    notifyListeners();
  }

  void retry() {
    unawaited(_subscriptions.load());
    unawaited(_expenses.load());
  }

  MonthlyAmount _amountOf(DateTime month) => MonthlyAmount(
    month: month,
    amount: _expenses.snapshot.items.inMonth(month).totalAmount,
  );

  List<Subscription> get _active => _subscriptions.snapshot.items.active;

  List<ExpenseEntry> get _monthlyExpenses =>
      _expenses.snapshot.items.inMonth(_clock());
}
