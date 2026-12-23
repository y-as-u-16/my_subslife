import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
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
    details: [
      ('カテゴリ', event.categoryName),
      (
        '種類',
        switch (event) {
          SubscriptionEvent() => 'サブスクリプション',
          ExpenseEvent() => '手入力支出',
        },
      ),
      ('日付', DateFormat('yyyy年M月d日').format(event.date)),
    ],
    footer: FilledButton(
      onPressed: () => Navigator.pop(context),
      child: const Text('閉じる'),
    ),
  );
}
