import 'package:flutter/material.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/theme/reduced_motion.dart';
import 'package:subslife/core/theme/app_theme.dart';
import 'package:subslife/features/calendar/presentation/calendar_event.dart';
import 'package:table_calendar/table_calendar.dart';

/// 1 か月分の日付。引き落としの日はコイン、支出のある日は点で示す。
class PaymentCalendar extends StatelessWidget {
  const PaymentCalendar({
    required this.firstDay,
    required this.lastDay,
    required this.focusedDay,
    required this.today,
    required this.selectedDay,
    required this.eventsOn,
    required this.onDaySelected,
    required this.onPageChanged,
    super.key,
  });

  static const _rowHeight = 54.0;
  static const _weekdayHeight = 28.0;
  static const _maxTextScale = 1.3;

  final DateTime firstDay;
  final DateTime lastDay;
  final DateTime focusedDay;
  final DateTime today;
  final DateTime selectedDay;
  final List<CalendarEvent> Function(DateTime day) eventsOn;
  final OnDaySelected onDaySelected;
  final ValueChanged<DateTime> onPageChanged;

  @override
  Widget build(BuildContext context) {
    final weekdayStyle =
        Theme.of(context).textTheme.bodySmall ?? const TextStyle();
    return Material(
      color: context.colors.surface,
      borderRadius: AppTheme.cardRadius,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 12, 10, 14),
        // 7 列の幅は変えられないので、日付だけは文字の拡大に上限を置く。
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: _maxTextScale,
          child: Column(
            children: [
              TableCalendar<CalendarEvent>(
                firstDay: firstDay,
                lastDay: lastDay,
                focusedDay: focusedDay,
                locale: 'ja_JP',
                headerVisible: false,
                availableGestures: AvailableGestures.horizontalSwipe,
                startingDayOfWeek: StartingDayOfWeek.monday,
                rowHeight: _rowHeight,
                daysOfWeekHeight: _weekdayHeight,
                pageAnimationEnabled: !context.reducesMotion,
                daysOfWeekStyle: DaysOfWeekStyle(
                  weekdayStyle: weekdayStyle,
                  weekendStyle: weekdayStyle,
                ),
                calendarStyle: const CalendarStyle(outsideDaysVisible: false),
                calendarBuilders: CalendarBuilders(
                  prioritizedBuilder: (_, day, _) => _buildDay(day),
                ),
                onDaySelected: onDaySelected,
                onPageChanged: onPageChanged,
              ),
              const SizedBox(height: 8),
              const _Legend(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDay(DateTime day) {
    final events = eventsOn(day);
    return _Day(
      day: day.day,
      isToday: isSameDay(day, today),
      isSelected: isSameDay(day, selectedDay),
      hasBilling: events.any((event) => event is SubscriptionEvent),
      hasExpense: events.any((event) => event is ExpenseEvent),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({
    required this.day,
    required this.isToday,
    required this.isSelected,
    required this.hasBilling,
    required this.hasExpense,
  });

  static const _circle = 36.0;
  static const _dot = 6.0;

  final int day;
  final bool isToday;
  final bool isSelected;
  final bool hasBilling;
  final bool hasExpense;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: _circle,
          height: _circle,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: hasBilling ? colors.coin : null,
            border: isSelected
                ? Border.all(color: colors.key, width: 2.5)
                : null,
          ),
          child: Text(
            '$day',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: hasBilling ? colors.onCoin : colors.text,
              fontWeight: hasBilling || isSelected || isToday
                  ? FontWeight.w700
                  : FontWeight.w400,
              decoration: isToday ? TextDecoration.underline : null,
              decorationThickness: 2,
            ),
          ),
        ),
        const SizedBox(height: 1),
        SizedBox.square(
          dimension: _dot,
          child: hasExpense ? _Mark(colors.key) : null,
        ),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = Theme.of(context).textTheme.bodySmall;
    return ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 6,
        children: [
          SizedBox.square(dimension: 12, child: _Mark(colors.coin)),
          Text('引き落とし', style: style),
          const SizedBox(width: 10),
          SizedBox.square(dimension: 6, child: _Mark(colors.key)),
          Text('支出', style: style),
        ],
      ),
    );
  }
}

class _Mark extends StatelessWidget {
  const _Mark(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}
