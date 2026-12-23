import 'package:subslife/core/time/date_only.dart';
import 'package:subslife/features/subscription/domain/billing_schedule.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';

class UpcomingPayment {
  const UpcomingPayment({
    required this.subscription,
    required this.date,
    required this.daysUntil,
  });

  final Subscription subscription;
  final DateTime date;

  /// 今日なら 0。
  final int daysUntil;
}

extension SubscriptionSummary on Iterable<Subscription> {
  static const _daysPerWeek = 7;

  List<Subscription> get active => withStatus(SubscriptionStatus.active);

  List<Subscription> withStatus(SubscriptionStatus status) =>
      where((item) => item.status == status).toList();

  double get totalMonthlyPrice =>
      fold(0, (sum, item) => sum + item.monthlyPrice);

  /// カテゴリごとの月額換算。合計は [totalMonthlyPrice] と一致する。
  Map<SubscriptionCategory, double> get monthlyPriceByCategory {
    final prices = <SubscriptionCategory, double>{};
    for (final item in this) {
      prices[item.category] = (prices[item.category] ?? 0) + item.monthlyPrice;
    }
    return prices;
  }

  /// 契約中のうち、今日から 7 日後までに請求されるもの。支払いの近い順。
  List<UpcomingPayment> paymentsWithinWeek(DateTime now) {
    final payments = <UpcomingPayment>[];
    for (final item in active) {
      final date = item.nextBillingDate(from: now);
      final daysUntil = now.daysUntil(date);
      if (daysUntil < 0 || daysUntil > _daysPerWeek) continue;
      payments.add(
        UpcomingPayment(subscription: item, date: date, daysUntil: daysUntil),
      );
    }
    return payments..sort((a, b) => a.date.compareTo(b.date));
  }
}
