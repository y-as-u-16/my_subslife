import 'package:subslife/core/money/money.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';

/// カレンダーの 1 日に並べる、支払いの予定か支出の記録。
sealed class CalendarEvent {
  const CalendarEvent();

  String get title;

  Money get amount;

  /// 合計の通貨に直した金額。直す必要が無いときと、レートが分からないときは null。
  Money? get converted;

  DateTime get date;
}

final class SubscriptionEvent extends CalendarEvent {
  const SubscriptionEvent(
    this.subscription, {
    required this.date,
    this.converted,
  });

  final Subscription subscription;

  @override
  final DateTime date;

  @override
  final Money? converted;

  @override
  String get title => subscription.name;

  @override
  Money get amount => subscription.charge;
}

final class ExpenseEvent extends CalendarEvent {
  const ExpenseEvent(this.expense, {required this.amount});

  final ExpenseEntry expense;

  /// 支出は、合計の通貨で入力されている。
  @override
  final Money amount;

  @override
  Money? get converted => null;

  @override
  String get title => expense.description;

  @override
  DateTime get date => expense.date;
}
