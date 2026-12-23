import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/core/repository/repository_snapshot.dart';
import 'package:subslife/core/time/day_changes.dart';
import 'package:subslife/features/budget/domain/budget_settings.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/features/home/presentation/home_view_model.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';

import '../../../support/fake_repositories.dart';
import '../../../support/samples.dart';

void main() {
  late FakeSubscriptionRepository subscriptions;
  late FakeExpenseRepository expenses;
  late FakeBudgetRepository budget;
  late DateTime now;
  late DayChanges dayChanges;
  late HomeViewModel viewModel;

  setUp(() {
    subscriptions = FakeSubscriptionRepository();
    expenses = FakeExpenseRepository();
    budget = FakeBudgetRepository();
    now = DateTime(2025, 1, 20, 9);
    viewModel = HomeViewModel(
      subscriptions: subscriptions,
      expenses: expenses,
      budget: budget,
      clock: () => now,
      dayChanges: dayChanges = DayChanges(() => now),
    );
  });

  test('開いたときに 3 つの Repository を読み込む', () {
    viewModel.load();

    expect(subscriptions.loadCount, 1);
    expect(expenses.loadCount, 1);
    expect(budget.loadCount, 1);
  });

  test('どれか 1 つでも読み込み中なら、読み込み中とする', () {
    expect(viewModel.isLoading, isFalse);

    expenses.emit(isLoading: true);
    expect(viewModel.isLoading, isTrue);

    expenses.emit();
    budget.isLoading = true;
    expect(viewModel.isLoading, isTrue);
  });

  test('支出かサブスクが読めないときだけ、読み込みの失敗とする', () {
    expect(viewModel.isLoadFailed, isFalse);

    expenses.emit(
      failure: const RepositoryFailure(RepositoryOperation.add, '書けない'),
    );
    expect(viewModel.isLoadFailed, isFalse);

    subscriptions.emit(
      failure: const RepositoryFailure(RepositoryOperation.load, '読めない'),
    );
    expect(viewModel.isLoadFailed, isTrue);
  });

  test('契約中の月額換算と今月の支出を合計する', () {
    subscriptions.emit(
      items: [
        subscription(price: 1000),
        subscription(
          id: 'yearly',
          price: 12000,
          billingCycle: BillingCycle.yearly,
        ),
        subscription(id: 'cancelled', status: SubscriptionStatus.cancelled),
      ],
    );
    expenses.emit(
      items: [
        expense(amount: 500),
        expense(id: 'last-month', amount: 9999, date: DateTime(2024, 12, 10)),
      ],
    );

    expect(viewModel.activeSubscriptionCount, 2);
    expect(viewModel.expenseCount, 1);
    expect(viewModel.subscriptionTotal, 2000);
    expect(viewModel.expenseTotal, 500);
    expect(viewModel.total, 2500);
  });

  test('予算の判定は、警告の割合に達すると注意、予算を超えると超過になる', () {
    BudgetStatus statusOf(double amount) {
      expenses.emit(items: [expense(amount: amount)]);
      return viewModel.budgetStatus;
    }

    budget.settings = const BudgetSettings(monthlyBudget: 1000);

    expect(statusOf(799), BudgetStatus.good);
    expect(statusOf(800), BudgetStatus.warning);
    expect(statusOf(1000), BudgetStatus.warning);
    expect(statusOf(1001), BudgetStatus.exceeded);
    expect(viewModel.budgetProgress, 1);
    expect(viewModel.monthlyBudget, 1000);
    expect(viewModel.remainingBudget, -1);
  });

  test('今週の予定は近い順に 4 件まで出し、件数は全部を数える', () {
    subscriptions.emit(
      items: [
        for (final day in [25, 21, 24, 22, 23])
          subscription(id: '$day', startDate: DateTime(2024, 5, day, 9)),
      ],
    );

    expect(viewModel.upcomingCount, 5);
    expect(viewModel.upcomingPayments.map((item) => item.subscription.id), [
      '21',
      '22',
      '23',
      '24',
    ]);
    expect(viewModel.upcomingPayments.map((item) => item.daysUntil), [
      1,
      2,
      3,
      4,
    ]);
  });

  test('カテゴリは金額の大きい順に 4 つまで、今月の支出に占める割合を付ける', () {
    expenses.emit(
      items: [
        expense(id: '1', amount: 100),
        expense(id: '2', amount: 400, category: ExpenseCategory.shopping),
        expense(id: '3', amount: 200, category: ExpenseCategory.utility),
        expense(id: '4', amount: 250, category: ExpenseCategory.medical),
        expense(id: '5', amount: 50, category: ExpenseCategory.other),
      ],
    );

    final categories = viewModel.topCategories;

    expect(categories.map((item) => item.category), [
      ExpenseCategory.shopping,
      ExpenseCategory.medical,
      ExpenseCategory.utility,
      ExpenseCategory.food,
    ]);
    expect(categories.first.amount, 400);
    expect(categories.first.ratio, 0.4);
  });

  test('合計が 0 円でも割合を 0 として返す', () {
    expenses.emit(items: [expense(amount: 0)]);

    expect(viewModel.topCategories.single.ratio, 0);
  });

  test('最近の支出は、サブスク由来を除いて 5 件まで出す', () {
    expenses.emit(
      items: [
        expense(id: 'sub', isSubscription: true),
        for (var i = 0; i < 6; i++) expense(id: '$i'),
      ],
    );

    expect(viewModel.recentExpenses.map((item) => item.id), [
      '0',
      '1',
      '2',
      '3',
      '4',
    ]);
  });

  test('起動したまま月をまたぐと、新しい月の支出に切り替わる', () {
    var notifications = 0;
    expenses.emit(
      items: [
        expense(id: 'january', amount: 100),
        expense(id: 'february', amount: 900, date: DateTime(2025, 2, 10)),
      ],
    );

    expect(viewModel.expenseTotal, 100);

    viewModel.addListener(() => notifications++);
    now = DateTime(2025, 2);
    dayChanges.check();

    expect(notifications, 1);
    expect(viewModel.month, now);
    expect(viewModel.expenseTotal, 900);
  });

  test('どのデータが変わっても画面へ伝える', () async {
    var notifications = 0;
    viewModel.addListener(() => notifications++);

    subscriptions.emit();
    expenses.emit();
    await budget.setMonthlyBudget(1);

    expect(notifications, 3);
  });
}
