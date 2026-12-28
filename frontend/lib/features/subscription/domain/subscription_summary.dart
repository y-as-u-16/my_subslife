import 'package:subslife/core/money/money.dart';
import 'package:subslife/core/time/date_only.dart';
import 'package:subslife/features/currency/domain/money_converter.dart';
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

  MoneyTotal monthlyTotal(MoneyConverter converter) =>
      converter.total(map((item) => item.monthlyCharge));

  /// カテゴリごとの月額換算。足すと [monthlyTotal] になる。
  ///
  /// 1 件も換算できないカテゴリは、0 と出さずに外す。
  Map<SubscriptionCategory, Money> monthlyAmounts(MoneyConverter converter) {
    final convertible = where(
      (item) => converter.convert(item.charge) != null,
    ).toList();
    return {
      for (final category in convertible.map((item) => item.category).toSet())
        category: convertible
            .where((item) => item.category == category)
            .monthlyTotal(converter)
            .money,
    };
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
