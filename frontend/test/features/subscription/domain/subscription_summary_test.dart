import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';
import 'package:subslife/features/subscription/domain/subscription_summary.dart';

import '../../../support/samples.dart';

void main() {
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

    expect(items.active.totalMonthlyPrice, 1000 + 100 + 200 + 50);
    expect(items.withStatus(SubscriptionStatus.cancelled).single.id, '5');
  });

  test('7 日以内の予定は、ちょうど今と 7 日後を含まない', () {
    final now = DateTime(2025, 6, 10, 12);
    Subscription due(String id, Duration after, [SubscriptionStatus? status]) =>
        subscription(
          id: id,
          nextBillingDate: now.add(after),
          status: status ?? SubscriptionStatus.active,
        );
    final items = [
      due('now', Duration.zero),
      due('soon', const Duration(seconds: 1)),
      due('almost', const Duration(days: 7) - const Duration(seconds: 1)),
      due('week', const Duration(days: 7)),
      due('trial', const Duration(days: 1), SubscriptionStatus.trial),
    ];

    expect(items.billedWithinWeek(now).map((item) => item.id), [
      'soon',
      'almost',
    ]);
  });

  test('支払い周期の短い呼び名', () {
    expect(BillingCycle.values.map((cycle) => cycle.shortName), [
      '月',
      '年',
      'カスタム',
    ]);
  });
}
