import 'dart:async';

import 'package:subslife/core/presentation/view_model.dart';
import 'package:subslife/core/time/clock.dart';
import 'package:subslife/features/budget/domain/budget_repository.dart';
import 'package:subslife/features/budget/domain/budget_settings.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/features/expense/domain/expense_repository.dart';
import 'package:subslife/features/expense/domain/expense_summary.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';
import 'package:subslife/features/subscription/domain/subscription_repository.dart';
import 'package:subslife/features/subscription/domain/subscription_summary.dart';

enum BudgetStatus { good, warning, exceeded }

class UpcomingPayment {
  const UpcomingPayment({required this.subscription, required this.daysUntil});

  final Subscription subscription;
  final int daysUntil;
}

class CategoryShare {
  const CategoryShare({
    required this.category,
    required this.amount,
    required this.ratio,
  });

  final ExpenseCategory category;
  final double amount;

  /// 今月の支出に占める割合（0〜1）。
  final double ratio;
}

class HomeViewModel extends ViewModel {
  HomeViewModel({
    required SubscriptionRepository subscriptions,
    required ExpenseRepository expenses,
    required BudgetRepository budget,
    required Clock clock,
    required DateTime startedAt,
  }) : _subscriptions = subscriptions,
       _expenses = expenses,
       _budget = budget,
       _clock = clock,
       _month = startedAt {
    listenTo(subscriptions.changes);
    listenTo(expenses.changes);
    listenTo(budget.changes);
  }

  static const _maxUpcoming = 4;
  static const _maxCategories = 4;
  static const _maxRecent = 5;

  final SubscriptionRepository _subscriptions;
  final ExpenseRepository _expenses;
  final BudgetRepository _budget;
  final Clock _clock;

  // 起動したまま月をまたいでも変わらないのは既知の不具合。直すまで動きを変えない。
  final DateTime _month;

  bool get isLoading =>
      _subscriptions.snapshot.isLoading ||
      _expenses.snapshot.isLoading ||
      _budget.isLoading;

  /// 読めなかったまま 0 円と出すと誤解を招くので、画面に知らせる。
  bool get isLoadFailed =>
      _subscriptions.snapshot.isLoadFailed || _expenses.snapshot.isLoadFailed;

  DateTime get month => _month;

  int get activeSubscriptionCount => _active.length;

  int get expenseCount => _monthly.length;

  double get subscriptionTotal => _active.totalMonthlyPrice;

  double get expenseTotal => _monthly.totalAmount;

  double get total => subscriptionTotal + expenseTotal;

  double get monthlyBudget => _budgetSettings.monthlyBudget;

  /// 予算の残り。超えた分は負になる。
  double get remainingBudget => monthlyBudget - total;

  double get budgetProgress => _budgetSettings.progressOf(total);

  BudgetStatus get budgetStatus {
    if (_budgetSettings.isExceededBy(total)) return BudgetStatus.exceeded;
    if (_budgetSettings.isWarning(total)) return BudgetStatus.warning;
    return BudgetStatus.good;
  }

  int get upcomingCount =>
      _subscriptions.snapshot.items.billedWithinWeek(_clock()).length;

  /// 支払いの近い順。
  List<UpcomingPayment> get upcomingPayments {
    final now = _clock();
    final items = _subscriptions.snapshot.items.billedWithinWeek(now)
      ..sort((a, b) => a.nextBillingDate.compareTo(b.nextBillingDate));
    return [
      for (final item in items.take(_maxUpcoming))
        UpcomingPayment(
          subscription: item,
          daysUntil: item.nextBillingDate.difference(now).inDays,
        ),
    ];
  }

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
          amount: amount,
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

  List<ExpenseEntry> get _monthly => _expenses.snapshot.items.inMonth(_month);

  BudgetSettings get _budgetSettings => _budget.settings;
}
