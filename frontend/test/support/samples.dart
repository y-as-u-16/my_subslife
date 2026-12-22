import 'package:subslife/features/expense/domain/expense_draft.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';
import 'package:subslife/features/subscription/domain/subscription_draft.dart';

final _defaultDate = DateTime(2025, 1, 15);

Subscription subscription({
  String id = 'sub-1',
  String name = 'Netflix',
  double price = 1490,
  BillingCycle billingCycle = BillingCycle.monthly,
  int? customCycleDays,
  DateTime? startDate,
  DateTime? nextBillingDate,
  SubscriptionCategory category = SubscriptionCategory.entertainment,
  SubscriptionStatus status = SubscriptionStatus.active,
  String? memo,
}) => Subscription(
  id: id,
  name: name,
  price: price,
  billingCycle: billingCycle,
  customCycleDays: customCycleDays,
  startDate: startDate ?? _defaultDate,
  nextBillingDate: nextBillingDate ?? _defaultDate,
  category: category,
  status: status,
  memo: memo,
  createdAt: _defaultDate,
  updatedAt: _defaultDate,
);

SubscriptionDraft subscriptionDraft({String name = 'Netflix', String? memo}) =>
    SubscriptionDraft(
      name: name,
      price: 1490,
      billingCycle: BillingCycle.custom,
      customCycleDays: 14,
      startDate: _defaultDate,
      nextBillingDate: DateTime(2025, 1, 29),
      category: SubscriptionCategory.work,
      status: SubscriptionStatus.trial,
      memo: memo,
    );

ExpenseEntry expense({
  String id = 'exp-1',
  double amount = 1200,
  ExpenseCategory category = ExpenseCategory.food,
  String description = 'ランチ',
  DateTime? date,
  bool isSubscription = false,
  String? subscriptionId,
}) => ExpenseEntry(
  id: id,
  amount: amount,
  category: category,
  description: description,
  date: date ?? _defaultDate,
  isSubscription: isSubscription,
  subscriptionId: subscriptionId,
  createdAt: _defaultDate,
);

ExpenseDraft expenseDraft({double amount = 800, DateTime? date}) =>
    ExpenseDraft(
      amount: amount,
      category: ExpenseCategory.transport,
      description: '電車',
      date: date ?? DateTime(2025, 2, 3, 8, 30),
    );
