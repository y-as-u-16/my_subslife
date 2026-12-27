import 'package:flutter/material.dart';
import 'package:subslife/core/l10n/l10n.dart';
import 'package:subslife/features/calendar/presentation/calendar_event.dart';
import 'package:subslife/features/expense/presentation/expense_labels.dart';
import 'package:subslife/features/expense/presentation/expense_style.dart';
import 'package:subslife/features/subscription/presentation/subscription_labels.dart';
import 'package:subslife/features/subscription/presentation/subscription_style.dart';

extension CalendarEventStyle on CalendarEvent {
  IconData get icon => switch (this) {
    SubscriptionEvent(:final subscription) => subscription.category.icon,
    ExpenseEvent(:final expense) => expense.category.icon,
  };

  String categoryLabel(AppLocalizations l10n) => switch (this) {
    SubscriptionEvent(:final subscription) => subscription.category.label(l10n),
    ExpenseEvent(:final expense) => expense.category.label(l10n),
  };
}
