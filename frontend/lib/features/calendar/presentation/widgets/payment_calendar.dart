import 'package:flutter/material.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/neumorphic_container.dart';
import 'package:subslife/features/calendar/presentation/calendar_event.dart';
import 'package:table_calendar/table_calendar.dart';

class PaymentCalendar extends StatefulWidget {
  const PaymentCalendar({
    required this.focusedDay,
    required this.selectedDay,
    required this.eventLoader,
    required this.onDaySelected,
    required this.onPageChanged,
    super.key,
  });

  final DateTime focusedDay;
  final DateTime selectedDay;
  final List<CalendarEvent> Function(DateTime day) eventLoader;
  final OnDaySelected onDaySelected;
  final ValueChanged<DateTime> onPageChanged;

  @override
  State<PaymentCalendar> createState() => _PaymentCalendarState();
}

class _PaymentCalendarState extends State<PaymentCalendar> {
  CalendarFormat _format = CalendarFormat.month;

  @override
  Widget build(BuildContext context) => NeumorphicContainer(
    padding: const EdgeInsets.all(16),
    borderRadius: 24,
    child: TableCalendar<CalendarEvent>(
      firstDay: DateTime.utc(2020),
      lastDay: DateTime.utc(2030, 12, 31),
      focusedDay: widget.focusedDay,
      calendarFormat: _format,
      eventLoader: widget.eventLoader,
      startingDayOfWeek: StartingDayOfWeek.monday,
      locale: 'ja_JP',
      calendarStyle: _calendarStyle,
      headerStyle: _headerStyle,
      daysOfWeekStyle: _daysOfWeekStyle,
      onDaySelected: widget.onDaySelected,
      onFormatChanged: (format) => setState(() => _format = format),
      onPageChanged: widget.onPageChanged,
      selectedDayPredicate: (day) => isSameDay(widget.selectedDay, day),
    ),
  );

  static final _calendarStyle = CalendarStyle(
    outsideDaysVisible: false,
    weekendTextStyle: const TextStyle(
      color: AppColors.error,
      fontWeight: FontWeight.w500,
    ),
    defaultTextStyle: const TextStyle(
      color: AppColors.textPrimary,
      fontWeight: FontWeight.w500,
    ),
    markerDecoration: BoxDecoration(
      color: AppColors.accent,
      shape: BoxShape.circle,
    ),
    markersMaxCount: 3,
    selectedDecoration: BoxDecoration(
      gradient: AppColors.primaryGradient,
      shape: BoxShape.circle,
      boxShadow: [
        BoxShadow(
          color: AppColors.primary.withValues(alpha: 0.3),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    todayDecoration: BoxDecoration(
      color: AppColors.primaryContainer,
      shape: BoxShape.circle,
    ),
    todayTextStyle: TextStyle(
      color: AppColors.primary,
      fontWeight: FontWeight.w700,
    ),
    selectedTextStyle: const TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.w700,
    ),
  );
  static final _headerStyle = HeaderStyle(
    formatButtonVisible: true,
    titleCentered: true,
    formatButtonShowsNext: false,
    formatButtonDecoration: BoxDecoration(
      gradient: AppColors.primaryGradient,
      borderRadius: BorderRadius.circular(14),
      boxShadow: [
        BoxShadow(
          color: AppColors.primary.withValues(alpha: 0.3),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    formatButtonTextStyle: const TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.w600,
      fontSize: 13,
    ),
    titleTextStyle: const TextStyle(
      color: AppColors.textPrimary,
      fontSize: 18,
      fontWeight: FontWeight.w700,
    ),
    leftChevronIcon: const _Chevron(Icons.chevron_left),
    rightChevronIcon: const _Chevron(Icons.chevron_right),
  );
  static const _daysOfWeekStyle = DaysOfWeekStyle(
    weekdayStyle: TextStyle(
      color: AppColors.textSecondary,
      fontWeight: FontWeight.w600,
      fontSize: 12,
    ),
    weekendStyle: TextStyle(
      color: AppColors.error,
      fontWeight: FontWeight.w600,
      fontSize: 12,
    ),
  );
}

class _Chevron extends StatelessWidget {
  const _Chevron(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: AppColors.surface,
      shape: BoxShape.circle,
      boxShadow: AppColors.neumorphicSoft,
    ),
    child: Icon(icon, color: AppColors.textSecondary, size: 20),
  );
}
