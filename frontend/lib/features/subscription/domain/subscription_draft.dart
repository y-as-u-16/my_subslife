import 'package:subslife/core/money/currency.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';

/// フォームの入力内容。id と作成・更新日時は Repository が付ける。
class SubscriptionDraft {
  const SubscriptionDraft({
    required this.name,
    required this.price,
    required this.currency,
    required this.billingCycle,
    required this.startDate,
    required this.category,
    required this.status,
    this.customCycleDays,
    this.memo,
  });

  final String name;
  final double price;
  final Currency currency;
  final BillingCycle billingCycle;
  final int? customCycleDays;
  final DateTime startDate;
  final SubscriptionCategory category;
  final SubscriptionStatus status;
  final String? memo;
}
