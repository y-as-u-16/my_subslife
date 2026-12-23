import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:subslife/core/format/amount_format.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/detail_sheet.dart';
import 'package:subslife/core/widgets/neumorphic_container.dart';
import 'package:subslife/features/calendar/presentation/calendar_event.dart';
import 'package:subslife/features/calendar/presentation/calendar_event_style.dart';

class EventDetailSheet extends StatelessWidget {
  const EventDetailSheet({required this.event, super.key});

  final CalendarEvent event;

  @override
  Widget build(BuildContext context) => DetailSheet(
    icon: event.icon,
    color: event.color,
    title: event.title,
    amount: formatYen(event.amount),
    details: [
      ('カテゴリ', event.categoryName),
      (
        '種類',
        switch (event) {
          SubscriptionEvent() => 'サブスクリプション',
          ExpenseEvent() => '手入力支出',
        },
      ),
      ('日付', DateFormat('yyyy/M/d').format(event.date)),
    ],
    footer: NeumorphicButton(
      onPressed: () => Navigator.pop(context),
      width: double.infinity,
      gradient: AppColors.primaryGradient,
      child: const Center(
        child: Text(
          '閉じる',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ),
  );
}
