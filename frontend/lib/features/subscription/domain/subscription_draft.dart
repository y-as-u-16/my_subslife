import 'package:subslife/features/subscription/domain/subscription.dart';

/// フォームの入力内容。id と作成・更新日時は Repository が付ける。
class SubscriptionDraft {
  const SubscriptionDraft({
    required this.name,
    required this.price,
    required this.billingCycle,
    required this.startDate,
    required this.nextBillingDate,
    required this.category,
    required this.status,
    this.customCycleDays,
    this.memo,
  });

  final String name;
  final double price;
  final BillingCycle billingCycle;
  final int? customCycleDays;
  final DateTime startDate;
  final DateTime nextBillingDate;
  final SubscriptionCategory category;
  final SubscriptionStatus status;
  final String? memo;
}
