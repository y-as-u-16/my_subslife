import 'package:flutter/material.dart';
import 'package:subslife/core/format/amount_format.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/category_label.dart';
import 'package:subslife/core/widgets/neumorphic_container.dart';
import 'package:subslife/core/widgets/tinted_icon.dart';
import 'package:subslife/features/calendar/presentation/calendar_event.dart';
import 'package:subslife/features/calendar/presentation/calendar_event_style.dart';

class EventCard extends StatelessWidget {
  const EventCard({required this.event, required this.onTap, super.key});

  final CalendarEvent event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (kindLabel, amountLabel) = switch (event) {
      SubscriptionEvent() => ('定期', '支払日'),
      ExpenseEvent() => ('支出', '記録'),
    };

    return NeumorphicCard(
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      child: Row(
        children: [
          TintedIcon(
            icon: event.icon,
            color: event.color,
            boxSize: 48,
            iconSize: 22,
            borderRadius: 14,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    CategoryLabel(event.categoryName),
                    const SizedBox(width: 8),
                    Text(
                      kindLabel,
                      style: TextStyle(
                        fontSize: 11,
                        color: event.color,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatYen(event.amount),
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: event.color,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                amountLabel,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
