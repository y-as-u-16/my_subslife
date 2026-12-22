import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';

/// カレンダーの 1 日に並べる、支払いの予定か支出の記録。
sealed class CalendarEvent {
  const CalendarEvent();

  String get title;

  double get amount;

  DateTime get date;

  String get categoryName;
}

final class SubscriptionEvent extends CalendarEvent {
  const SubscriptionEvent(this.subscription, {required this.date});

  final Subscription subscription;

  @override
  final DateTime date;

  @override
  String get title => subscription.name;

  @override
  double get amount => subscription.price;

  @override
  String get categoryName => subscription.category.displayName;
}

final class ExpenseEvent extends CalendarEvent {
  const ExpenseEvent(this.expense);

  final ExpenseEntry expense;

  @override
  String get title => expense.description;

  @override
  double get amount => expense.amount;

  @override
  DateTime get date => expense.date;

  @override
  String get categoryName => expense.category.displayName;
}
