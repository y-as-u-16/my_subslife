import 'package:subslife/core/money/currency.dart';
import 'package:subslife/core/money/money.dart';
import 'package:subslife/features/expense/domain/expense_draft.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';
import 'package:subslife/features/subscription/domain/subscription_draft.dart';

final _defaultDate = DateTime(2025, 1, 15);

Money yen(double amount, {bool isApproximate = false}) =>
    Money(amount, Currency.jpy, isApproximate: isApproximate);

Money dollars(double amount, {bool isApproximate = false}) =>
    Money(amount, Currency.usd, isApproximate: isApproximate);

Subscription subscription({
  String id = 'sub-1',
  String name = 'Netflix',
  double price = 1490,
  Currency currency = Currency.jpy,
  BillingCycle billingCycle = BillingCycle.monthly,
  int? customCycleDays,
  DateTime? startDate,
  SubscriptionCategory category = SubscriptionCategory.entertainment,
  SubscriptionStatus status = SubscriptionStatus.active,
  String? memo,
}) => Subscription(
  id: id,
  name: name,
  price: price,
  currency: currency,
  billingCycle: billingCycle,
  customCycleDays: customCycleDays,
  startDate: startDate ?? _defaultDate,
  category: category,
  status: status,
  memo: memo,
  createdAt: _defaultDate,
  updatedAt: _defaultDate,
);

SubscriptionDraft subscriptionDraft({
  String name = 'Netflix',
  double price = 1490,
  Currency currency = Currency.jpy,
  String? memo,
}) => SubscriptionDraft(
  name: name,
  price: price,
  currency: currency,
  billingCycle: BillingCycle.custom,
  customCycleDays: 14,
  startDate: _defaultDate,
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
