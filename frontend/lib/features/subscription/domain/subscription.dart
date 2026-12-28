import 'package:subslife/core/money/currency.dart';
import 'package:subslife/core/money/money.dart';

enum BillingCycle {
  monthly('monthly'),
  yearly('yearly'),
  custom('custom');

  const BillingCycle(this.value);

  /// 保存に使う値。既存のデータを読むため変えられない。
  final String value;
}

enum SubscriptionCategory {
  entertainment('entertainment'),
  work('work'),
  lifestyle('lifestyle'),
  education('education'),
  health('health'),
  other('other');

  const SubscriptionCategory(this.value);

  /// 保存に使う値。既存のデータを読むため変えられない。
  final String value;
}

enum SubscriptionStatus {
  active('active'),
  cancelled('cancelled'),
  trial('trial');

  const SubscriptionStatus(this.value);

  /// 保存に使う値。既存のデータを読むため変えられない。
  final String value;
}

class Subscription {
  const Subscription({
    required this.id,
    required this.name,
    required this.price,
    required this.billingCycle,
    required this.startDate,
    required this.category,
    required this.createdAt,
    required this.updatedAt,
    this.currency = Currency.jpy,
    this.customCycleDays,
    this.status = SubscriptionStatus.active,
    this.memo,
  });

  static const _daysPerMonth = 30.0;

  final String id;
  final String name;
  final double price;
  final Currency currency;
  final BillingCycle billingCycle;

  /// [billingCycle] が [BillingCycle.custom] のときだけ入る。
  final int? customCycleDays;

  final DateTime startDate;
  final SubscriptionCategory category;
  final SubscriptionStatus status;
  final String? memo;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// 1 回の請求額。
  Money get charge => Money(price, currency);

  /// 1 か月あたりに直した金額。
  Money get monthlyCharge {
    final days = customCycleDays;
    return charge.withAmount(switch (billingCycle) {
      BillingCycle.monthly => price,
      BillingCycle.yearly => price / 12,
      BillingCycle.custom =>
        days == null || days <= 0 ? price : price / (days / _daysPerMonth),
    });
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Subscription && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
