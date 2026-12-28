import 'dart:async';

import 'package:subslife/core/money/currency.dart';
import 'package:subslife/core/money/money.dart';
import 'package:subslife/core/presentation/view_model.dart';
import 'package:subslife/core/time/clock.dart';
import 'package:subslife/core/time/day_changes.dart';
import 'package:subslife/features/currency/domain/currency_repository.dart';
import 'package:subslife/features/currency/domain/money_converter.dart';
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
    required CurrencyRepository currency,
    required Clock clock,
    required DayChanges dayChanges,
  }) : _subscriptions = subscriptions,
       _expenses = expenses,
       _currency = currency,
       _clock = clock {
    listenTo(subscriptions.changes);
    listenTo(expenses.changes);
    listenTo(currency.changes);
    listenTo(dayChanges.stream);
  }

  static const _trendMonths = 6;

  final SubscriptionRepository _subscriptions;
  final ExpenseRepository _expenses;
  final CurrencyRepository _currency;
  final Clock _clock;
  AnalyticsTab _selectedTab = AnalyticsTab.subscription;

  bool get isLoading =>
      _subscriptions.snapshot.isLoading || _expenses.snapshot.isLoading;

  bool get isLoadFailed =>
      _subscriptions.snapshot.isLoadFailed || _expenses.snapshot.isLoadFailed;

  AnalyticsTab get selectedTab => _selectedTab;

  /// 合計の通貨。
  Currency get currency => _currency.totalCurrency;

  MoneyTotal get subscriptionTotal => _active.monthlyTotal(_currency.converter);

  Money get expenseTotal => Money(_monthlyExpenses.totalAmount, currency);

  Money get total {
    final subscriptions = subscriptionTotal.money;
    return subscriptions.withAmount(subscriptions.amount + expenseTotal.amount);
  }

  Map<SubscriptionCategory, Money> get subscriptionAmounts =>
      _active.monthlyAmounts(_currency.converter);

  Map<ExpenseCategory, Money> get expenseAmounts => _monthlyExpenses
      .amountByCategory
      .map((category, amount) => MapEntry(category, Money(amount, currency)));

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
