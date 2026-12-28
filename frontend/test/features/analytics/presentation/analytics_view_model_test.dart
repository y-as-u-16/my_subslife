import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/core/time/day_changes.dart';
import 'package:subslife/features/analytics/presentation/analytics_view_model.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';

import '../../../support/fake_repositories.dart';
import '../../../support/samples.dart';

void main() {
  late FakeSubscriptionRepository subscriptions;
  late FakeExpenseRepository expenses;
  late DateTime now;
  late DayChanges dayChanges;
  late AnalyticsViewModel viewModel;

  setUp(() {
    subscriptions = FakeSubscriptionRepository();
    expenses = FakeExpenseRepository();
    now = DateTime(2025, 3, 20);
    dayChanges = DayChanges(() => now);
    viewModel = AnalyticsViewModel(
      subscriptions: subscriptions,
      expenses: expenses,
      currency: FakeCurrencyRepository(),
      clock: () => now,
      dayChanges: dayChanges,
    );
  });

  test('合計もカテゴリ別も、月額に換算して足す', () {
    subscriptions.emit(
      items: [
        subscription(price: 1000),
        subscription(
          id: 'yearly',
          price: 12000,
          billingCycle: BillingCycle.yearly,
        ),
        subscription(
          id: 'work',
          price: 500,
          category: SubscriptionCategory.work,
        ),
        subscription(id: 'cancelled', status: SubscriptionStatus.cancelled),
      ],
    );
    expenses.emit(items: [expense(amount: 300, date: DateTime(2025, 3, 5))]);

    expect(viewModel.subscriptionTotal.money, yen(2500));
    expect(viewModel.expenseTotal, yen(300));
    expect(viewModel.total, yen(2800));
    expect(viewModel.subscriptionAmounts, {
      SubscriptionCategory.entertainment: yen(2000),
      SubscriptionCategory.work: yen(500),
    });
  });

  test('支出のカテゴリ別は、今月の分だけを足す', () {
    expenses.emit(
      items: [
        expense(id: '1', amount: 100, date: DateTime(2025, 3, 5)),
        expense(id: '2', amount: 200, date: DateTime(2025, 3, 6)),
        expense(id: '3', amount: 999, date: DateTime(2025, 2, 5)),
      ],
    );

    expect(viewModel.expenseAmounts, {ExpenseCategory.food: yen(300)});
  });

  test('推移は年をまたいで 6 か月分を、支出のあった月だけ古い順に出す', () {
    expenses.emit(
      items: [
        expense(id: '1', amount: 300, date: DateTime(2025, 3, 5)),
        expense(id: '2', amount: 100, date: DateTime(2024, 10, 5)),
        expense(id: '3', amount: 999, date: DateTime(2024, 9, 5)),
      ],
    );

    final trend = viewModel.monthlyTrend;

    expect(trend.map((item) => item.month), [
      DateTime(2024, 10),
      DateTime(2025, 3),
    ]);
    expect(trend.map((item) => item.amount), [100, 300]);
  });

  test('サブスクの分析から始まり、支出に切り替えられる', () {
    var notifications = 0;
    viewModel.addListener(() => notifications++);
    expect(viewModel.selectedTab, AnalyticsTab.subscription);

    viewModel.selectTab(AnalyticsTab.expense);

    expect(viewModel.selectedTab, AnalyticsTab.expense);
    expect(notifications, 1);
  });

  test('日付が変わって月をまたぐと、新しい月の支出にする', () {
    expenses.emit(
      items: [
        expense(id: '1', amount: 100, date: DateTime(2025, 3, 5)),
        expense(id: '2', amount: 900, date: DateTime(2025, 4)),
      ],
    );
    var notifications = 0;
    viewModel.addListener(() => notifications++);
    expect(viewModel.expenseTotal, yen(100));

    now = DateTime(2025, 4);
    dayChanges.check();

    expect(notifications, 1);
    expect(viewModel.expenseTotal, yen(900));
  });

  test('どちらかが読み込み中なら、読み込み中とする', () {
    expect(viewModel.isLoading, isFalse);

    expenses.emit(isLoading: true);

    expect(viewModel.isLoading, isTrue);
  });

  test('どちらのデータが変わっても画面へ伝える', () {
    var notifications = 0;
    viewModel.addListener(() => notifications++);

    subscriptions.emit();
    expect(notifications, 1);
    expenses.emit();
    expect(notifications, 2);
  });

  test('読み込みに失敗すると知らせ、やり直すと両方を読み直す', () {
    expect(viewModel.isLoadFailed, isFalse);

    subscriptions.emit(isLoadFailed: true);
    expect(viewModel.isLoadFailed, isTrue);

    viewModel.retry();
    expect(subscriptions.loadCount, 1);
    expect(expenses.loadCount, 1);
  });
}
