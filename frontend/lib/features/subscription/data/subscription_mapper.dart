import 'package:subslife/core/money/currency.dart';
import 'package:subslife/features/subscription/domain/billing_schedule.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';

/// SQLite の列と同じ名前・同じ形で保存する。
///
/// `nextBillingDate` は、空にできない列なので保存したときの日付を入れる。
/// 日がたつと古くなるため、読むときは使わず、開始日から計算し直す。
Map<String, Object?> subscriptionToMap(Subscription subscription) => {
  'id': subscription.id,
  'name': subscription.name,
  'price': subscription.price,
  'currency': subscription.currency.code,
  'billingCycle': subscription.billingCycle.value,
  'customCycleDays': subscription.customCycleDays,
  'startDate': subscription.startDate.toIso8601String(),
  'nextBillingDate': subscription
      .nextBillingDate(from: subscription.updatedAt)
      .toIso8601String(),
  'category': subscription.category.value,
  'status': subscription.status.value,
  'memo': subscription.memo,
  'createdAt': subscription.createdAt.toIso8601String(),
  'updatedAt': subscription.updatedAt.toIso8601String(),
};

Subscription subscriptionFromMap(Map<String, Object?> map) => Subscription(
  id: map['id'] as String,
  name: map['name'] as String,
  price: (map['price'] as num).toDouble(),
  currency: Currency.fromCode(map['currency'] as String?),
  billingCycle: BillingCycle.values.firstWhere(
    (cycle) => cycle.value == map['billingCycle'],
    orElse: () => BillingCycle.monthly,
  ),
  customCycleDays: map['customCycleDays'] as int?,
  startDate: DateTime.parse(map['startDate'] as String),
  category: SubscriptionCategory.values.firstWhere(
    (category) => category.value == map['category'],
    orElse: () => SubscriptionCategory.other,
  ),
  status: SubscriptionStatus.values.firstWhere(
    (status) => status.value == map['status'],
    orElse: () => SubscriptionStatus.active,
  ),
  memo: map['memo'] as String?,
  createdAt: DateTime.parse(map['createdAt'] as String),
  updatedAt: DateTime.parse(map['updatedAt'] as String),
);
