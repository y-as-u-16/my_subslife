import 'dart:async';

import 'package:subslife/core/money/money.dart';
import 'package:subslife/core/presentation/view_model.dart';
import 'package:subslife/core/time/clock.dart';
import 'package:subslife/core/time/day_changes.dart';
import 'package:subslife/features/budget/domain/budget_repository.dart';
import 'package:subslife/features/budget/domain/budget_settings.dart';
import 'package:subslife/features/currency/domain/currency_repository.dart';
import 'package:subslife/features/currency/domain/money_converter.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/features/expense/domain/expense_repository.dart';
import 'package:subslife/features/expense/domain/expense_summary.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';
import 'package:subslife/features/subscription/domain/subscription_repository.dart';
import 'package:subslife/features/subscription/domain/subscription_summary.dart';

enum BudgetStatus { good, warning, exceeded }

class CategoryShare {
  const CategoryShare({
    required this.category,
    required this.amount,
    required this.ratio,
  });

  final ExpenseCategory category;
  final Money amount;

  /// 今月の支出に占める割合（0〜1）。
  final double ratio;
}

class HomeViewModel extends ViewModel {
  HomeViewModel({
    required SubscriptionRepository subscriptions,
    required ExpenseRepository expenses,
    required BudgetRepository budget,
    required CurrencyRepository currency,
    required Clock clock,
    required DayChanges dayChanges,
  }) : _subscriptions = subscriptions,
       _expenses = expenses,
       _budget = budget,
       _currency = currency,
       _clock = clock {
    listenTo(subscriptions.changes);
    listenTo(expenses.changes);
    listenTo(budget.changes);
    listenTo(currency.changes);
    listenTo(dayChanges.stream);
  }

  static const _maxUpcoming = 4;
  static const _maxCategories = 4;
  static const _maxRecent = 5;

  final SubscriptionRepository _subscriptions;
  final ExpenseRepository _expenses;
  final BudgetRepository _budget;
  final CurrencyRepository _currency;
  final Clock _clock;

  bool get isLoading =>
      _subscriptions.snapshot.isLoading ||
      _expenses.snapshot.isLoading ||
      _budget.isLoading;

  /// 読めなかったまま 0 円と出すと誤解を招くので、画面に知らせる。
  bool get isLoadFailed =>
      _subscriptions.snapshot.isLoadFailed || _expenses.snapshot.isLoadFailed;

  DateTime get month => _clock();

  int get activeSubscriptionCount => _active.length;

  int get expenseCount => _monthly.length;

  MoneyTotal get subscriptionTotal => _active.monthlyTotal(_currency.converter);

  Money get expenseTotal => _moneyOf(_monthly.totalAmount);

  Money get total {
    final subscriptions = subscriptionTotal.money;
    return subscriptions.withAmount(subscriptions.amount + expenseTotal.amount);
  }

  Money get monthlyBudget => _moneyOf(_budgetSettings.monthlyBudget);

  /// 予算の残り。超えた分は負になる。
  Money get remainingBudget {
    final total = this.total;
    return total.withAmount(monthlyBudget.amount - total.amount);
  }

  double get budgetProgress => _budgetSettings.progressOf(total.amount);

  BudgetStatus get budgetStatus {
    final spending = total.amount;
    if (_budgetSettings.isExceededBy(spending)) return BudgetStatus.exceeded;
    if (_budgetSettings.isWarning(spending)) return BudgetStatus.warning;
    return BudgetStatus.good;
  }

  int get upcomingCount => _weeklyPayments.length;

  /// 支払いの近い順。
  List<UpcomingPayment> get upcomingPayments =>
      _weeklyPayments.take(_maxUpcoming).toList();

  /// 合計の通貨に直した請求額。直す必要が無いときと、レートが分からないときは null。
  Money? convertedChargeOf(Subscription subscription) =>
      _currency.converter.convertedOf(subscription.charge);

  Money amountOf(ExpenseEntry expense) => _moneyOf(expense.amount);

  /// 金額の大きい順。
  List<CategoryShare> get topCategories {
    final monthly = _monthly;
    final total = monthly.totalAmount;
    final amounts = monthly.amountByCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return [
      for (final MapEntry(key: category, value: amount) in amounts.take(
        _maxCategories,
      ))
        CategoryShare(
          category: category,
          amount: _moneyOf(amount),
          ratio: total > 0 ? amount / total : 0,
        ),
    ];
  }

  List<ExpenseEntry> get recentExpenses =>
      _monthly.where((item) => !item.isSubscription).take(_maxRecent).toList();

  void load() {
    unawaited(_subscriptions.load());
    unawaited(_expenses.load());
    unawaited(_budget.load());
  }

  List<Subscription> get _active => _subscriptions.snapshot.items.active;

  List<UpcomingPayment> get _weeklyPayments =>
      _subscriptions.snapshot.items.paymentsWithinWeek(_clock());

  List<ExpenseEntry> get _monthly => _expenses.snapshot.items.inMonth(month);

  BudgetSettings get _budgetSettings =>
      _budget.settings.copyWith(currency: _currency.totalCurrency);

  Money _moneyOf(double amount) => Money(amount, _currency.totalCurrency);
}
