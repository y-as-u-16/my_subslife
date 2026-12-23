import 'package:flutter/material.dart';
import 'package:subslife/features/calendar/presentation/calendar_event.dart';
import 'package:subslife/features/expense/presentation/expense_style.dart';
import 'package:subslife/features/subscription/presentation/subscription_style.dart';

extension CalendarEventStyle on CalendarEvent {
  Color get color => switch (this) {
    SubscriptionEvent(:final subscription) => subscription.category.color,
    ExpenseEvent(:final expense) => expense.category.color,
  };

  IconData get icon => switch (this) {
    SubscriptionEvent(:final subscription) => subscription.category.icon,
    ExpenseEvent(:final expense) => expense.category.icon,
  };
}
