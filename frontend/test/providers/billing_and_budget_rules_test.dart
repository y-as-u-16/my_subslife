import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';
import 'package:subslife/features/budget/presentation/budget_provider.dart';
import 'package:subslife/features/expense/presentation/expense_provider.dart';
import 'package:subslife/features/subscription/presentation/subscription_provider.dart';
import 'package:subslife/core/database/database_service.dart';

import '../support/legacy_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late LegacyDatabase database;

  setUp(() async {
    database = await LegacyDatabase.prepare();
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() async {
    await DatabaseService().close();
    database.dispose();
  });

  group('次回請求日', () {
    Future<DateTime> nextBillingDate(
      DateTime start,
      BillingCycle cycle, [
      int? days,
    ]) async {
      final provider = SubscriptionProvider();
      await provider.addSubscriptionWithParams(
        name: 'test',
        price: 100,
        billingCycle: cycle,
        customCycleDays: days,
        startDate: start,
        category: SubscriptionCategory.other,
      );
      return provider.subscriptions.single.nextBillingDate;
    }

    test('月額は、今日より後の最初の同じ日になる', () async {
      final next = await nextBillingDate(
        DateTime(2024, 1, 15),
        BillingCycle.monthly,
      );
      expect(next.day, 15);
      expect(next.isBefore(DateTime.now()), isFalse);
      expect(
        DateTime(next.year, next.month - 1, 15).isBefore(DateTime.now()),
        isTrue,
      );
    });

    test('月末に始まる月額は、翌月にあふれた日へずれたままになる', () async {
      final next = await nextBillingDate(
        DateTime(2024, 1, 31),
        BillingCycle.monthly,
      );
      expect(next.day, 2);
    });

    test('カスタムは日数ずつ進める', () async {
      final start = DateTime(2024, 1, 1);
      final next = await nextBillingDate(start, BillingCycle.custom, 10);
      expect(next.difference(start).inDays % 10, 0);
      expect(next.isBefore(DateTime.now()), isFalse);
    });

    test('未来の開始日はそのまま次回請求日になる', () async {
      final start = DateTime(DateTime.now().year + 2, 5, 31);
      expect(await nextBillingDate(start, BillingCycle.yearly), start);
    });
  });

  test('契約中のものだけを月額に換算して合計する', () async {
    await database.create(
      subscriptions: [
        subscriptionRow(price: 1000),
        subscriptionRow(id: '2', price: 1200, billingCycle: 'yearly'),
        subscriptionRow(
          id: '3',
          price: 100,
          billingCycle: 'custom',
          customCycleDays: 15,
        ),
        subscriptionRow(id: '4', price: 50, billingCycle: 'custom'),
        subscriptionRow(id: '5', price: 5000, status: 'cancelled'),
        subscriptionRow(id: '6', price: 5000, status: 'trial'),
      ],
    );
    final provider = SubscriptionProvider();
    await provider.initialize();

    expect(provider.totalMonthlyAmount, 1000 + 100 + 200 + 50);
    expect(provider.totalYearlyAmount, 1350 * 12);
    expect(provider.cancelledSubscriptions.single.id, '5');
  });

  test('月別の支出は前月末日の 0 時より後から数える', () async {
    await database.create(
      expenses: [
        expenseRow(id: 'a', date: '2025-01-31T00:00:00.000'),
        expenseRow(id: 'b', date: '2025-01-31T00:00:00.001'),
        expenseRow(id: 'c', date: '2025-02-01T00:00:00.000'),
        expenseRow(id: 'd', date: '2025-02-28T23:59:59.999'),
        expenseRow(id: 'e', date: '2025-03-01T00:00:00.000'),
      ],
    );
    final provider = ExpenseProvider();
    await provider.initialize();

    final ids = provider
        .getExpensesForMonth(DateTime(2025, 2))
        .map((expense) => expense.id);
    expect(ids, ['d', 'c', 'b']);
  });

  test('旧データの真偽値・未知の値・空の項目を読める', () async {
    await database.create(
      subscriptions: [
        subscriptionRow(
          billingCycle: 'weekly',
          category: 'unknown',
          status: 'paused',
        ),
      ],
      expenses: [
        expenseRow(
          category: 'unknown',
          isSubscription: 1,
          subscriptionId: 'sub-1',
          aiSuggested: 1,
        ),
      ],
    );
    final subscription = (await DatabaseService().getAllSubscriptions()).single;
    expect(subscription.billingCycle, BillingCycle.monthly);
    expect(subscription.category, SubscriptionCategory.other);
    expect(subscription.status, SubscriptionStatus.active);
    expect(subscription.memo, isNull);

    final expense = (await DatabaseService().getAllExpenseEntries()).single;
    expect(expense.category, ExpenseCategory.other);
    expect(expense.isSubscription, isTrue);
    expect(expense.aiSuggested, isTrue);
    expect(expense.subscriptionId, 'sub-1');
  });

  group('予算の判定', () {
    test('進捗は 0〜1 に収め、警告は閾値以上、超過は予算を超えたとき', () async {
      final provider = BudgetProvider();
      await provider.initialize();

      expect(provider.monthlyBudget, 100000);
      expect(provider.getBudgetProgress(50000), 0.5);
      expect(provider.getBudgetProgress(150000), 1.0);
      expect(provider.isWarningLevel(79999), isFalse);
      expect(provider.isWarningLevel(80000), isTrue);
      expect(provider.isOverBudget(100000), isFalse);
      expect(provider.isOverBudget(100001), isTrue);
    });

    test('予算が 0 なら進捗は 0 で、支出があれば超過になる', () async {
      final provider = BudgetProvider();
      await provider.setMonthlyBudget(0);

      expect(provider.getBudgetProgress(100), 0);
      expect(provider.isWarningLevel(100), isFalse);
      expect(provider.isOverBudget(100), isTrue);
    });

    test('範囲外の値は受け付けない', () async {
      final provider = BudgetProvider();
      await expectLater(provider.setMonthlyBudget(-1), throwsArgumentError);
      await expectLater(provider.setWarningThreshold(1.1), throwsArgumentError);
      await expectLater(
        provider.setWarningThreshold(-0.1),
        throwsArgumentError,
      );
    });
  });
}
