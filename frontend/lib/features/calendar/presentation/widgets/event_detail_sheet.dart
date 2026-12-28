import 'package:flutter/material.dart';
import 'package:subslife/core/format/date_format.dart';
import 'package:subslife/core/l10n/l10n.dart';
import 'package:subslife/core/widgets/detail_sheet.dart';
import 'package:subslife/features/calendar/presentation/calendar_event.dart';
import 'package:subslife/features/calendar/presentation/calendar_event_style.dart';

class EventDetailSheet extends StatelessWidget {
  const EventDetailSheet({required this.event, super.key});

  final CalendarEvent event;

  @override
  Widget build(BuildContext context) => DetailSheet(
    icon: event.icon,
    title: event.title,
    amount: event.amount,
    converted: event.converted,
    details: [
      (context.l10n.commonCategory, event.categoryLabel(context.l10n)),
      (
        context.l10n.calendarEventKind,
        switch (event) {
          SubscriptionEvent() => context.l10n.calendarEventSubscription,
          ExpenseEvent() => context.l10n.calendarEventExpense,
        },
      ),
      (context.l10n.calendarEventDate, context.l10n.dateLabel(event.date)),
    ],
    footer: FilledButton(
      onPressed: () => Navigator.pop(context),
      child: Text(context.l10n.commonClose),
    ),
  );
}
