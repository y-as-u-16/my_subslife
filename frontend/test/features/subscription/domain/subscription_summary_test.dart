import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/core/money/currency.dart';
import 'package:subslife/features/currency/domain/money_converter.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';
import 'package:subslife/features/subscription/domain/subscription_summary.dart';

import '../../../support/fake_rates.dart';
import '../../../support/samples.dart';

void main() {
  const inYen = MoneyConverter(currency: Currency.jpy);

  test('契約中のものだけを月額に換算して合計する', () {
    final items = [
      subscription(price: 1000),
      subscription(id: '2', price: 1200, billingCycle: BillingCycle.yearly),
      subscription(
        id: '3',
        price: 100,
        billingCycle: BillingCycle.custom,
        customCycleDays: 15,
      ),
      subscription(id: '4', price: 50, billingCycle: BillingCycle.custom),
      subscription(id: '5', price: 5000, status: SubscriptionStatus.cancelled),
      subscription(id: '6', price: 5000, status: SubscriptionStatus.trial),
    ];

    expect(items.active.monthlyTotal(inYen).money, yen(1000 + 100 + 200 + 50));
    expect(items.withStatus(SubscriptionStatus.cancelled).single.id, '5');
  });

  test('日数が 0 日のカスタムは、換算せずに料金のまま足す', () {
    final item = subscription(
      price: 50,
      billingCycle: BillingCycle.custom,
      customCycleDays: 0,
    );

    expect([item].monthlyTotal(inYen).money, yen(50));
  });

  test('カテゴリごとの月額換算を足すと、月額の合計になる', () {
    final items = [
      subscription(price: 1000),
      subscription(id: '2', price: 12000, billingCycle: BillingCycle.yearly),
      subscription(id: '3', price: 500, category: SubscriptionCategory.work),
    ];

    expect(items.monthlyAmounts(inYen), {
      SubscriptionCategory.entertainment: yen(2000),
      SubscriptionCategory.work: yen(500),
    });
    expect(items.monthlyTotal(inYen).money, yen(2500));
  });

  group('円とドルが混ざるとき', () {
    final items = [
      subscription(price: 1000),
      subscription(
        id: '2',
        price: 120,
        currency: Currency.usd,
        billingCycle: BillingCycle.yearly,
      ),
      subscription(
        id: '3',
        price: 9.99,
        currency: Currency.usd,
        category: SubscriptionCategory.work,
      ),
    ];

    test('合計もカテゴリ別も、1 つの通貨に換算する', () {
      final converter = MoneyConverter(
        currency: Currency.jpy,
        rates: yenRate(100),
      );

      expect(
        items.monthlyTotal(converter).money,
        yen(1000 + 1000 + 999, isApproximate: true),
      );
      expect(items.monthlyAmounts(converter), {
        SubscriptionCategory.entertainment: yen(2000, isApproximate: true),
        SubscriptionCategory.work: yen(999, isApproximate: true),
      });
    });

    test('レートが無ければ、換算できないカテゴリは出さない', () {
      expect(items.monthlyTotal(inYen).money, yen(1000));
      expect(items.monthlyTotal(inYen).missingCount, 2);
      expect(items.monthlyAmounts(inYen), {
        SubscriptionCategory.entertainment: yen(1000),
      });
    });
  });

  group('1 週間以内の支払い', () {
    Subscription startingOn(
      String id,
      DateTime startDate, [
      SubscriptionStatus status = SubscriptionStatus.active,
    ]) => subscription(id: id, startDate: startDate, status: status);

    test('今日から 7 日後までを、時刻に関係なく近い順に返す', () {
      final items = [
        startingOn('week', DateTime(2025, 1, 17, 23)),
        startingOn('yesterday', DateTime(2025, 1, 9)),
        startingOn('today', DateTime(2025, 1, 10)),
        startingOn('eighth', DateTime(2025, 1, 18)),
        startingOn('tomorrow', DateTime(2025, 1, 11, 8)),
      ];

      for (final now in [
        DateTime(2025, 6, 10),
        DateTime(2025, 6, 10, 23, 59, 59),
      ]) {
        final payments = items.paymentsWithinWeek(now);
        expect(payments.map((item) => (item.subscription.id, item.daysUntil)), [
          ('today', 0),
          ('tomorrow', 1),
          ('week', 7),
        ], reason: '$now');
        expect(payments.first.date, DateTime(2025, 6, 10));
      }
    });

    test('契約中のものだけを数える', () {
      final start = DateTime(2025, 1, 11);
      final items = [
        startingOn('active', start),
        startingOn('trial', start, SubscriptionStatus.trial),
        startingOn('cancelled', start, SubscriptionStatus.cancelled),
      ];

      final payments = items.paymentsWithinWeek(DateTime(2025, 6, 10));

      expect(payments.single.subscription.id, 'active');
    });

    test('日数の無いカスタムは、開始日を過ぎたら予定に出さない', () {
      final items = [
        subscription(
          startDate: DateTime(2025, 6, 9),
          billingCycle: BillingCycle.custom,
        ),
      ];

      expect(items.paymentsWithinWeek(DateTime(2025, 6, 9)), hasLength(1));
      expect(items.paymentsWithinWeek(DateTime(2025, 6, 10)), isEmpty);
    });
  });
}
