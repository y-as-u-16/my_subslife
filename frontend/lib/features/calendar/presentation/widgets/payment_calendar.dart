import 'package:flutter/material.dart';
import 'package:subslife/core/l10n/l10n.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/theme/app_theme.dart';
import 'package:subslife/core/theme/reduced_motion.dart';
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
                locale: context.l10n.localeName,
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
                  // 日付の中身は読み上げから外されるため、外側に重ねて伝える。
                  markerBuilder: (context, day, _) =>
                      _buildDaySemantics(context, day),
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

  Widget _buildDaySemantics(BuildContext context, DateTime day) =>
      Positioned.fill(
        child: Semantics(
          label: isSameDay(day, today) ? context.l10n.commonToday : null,
          selected: isSameDay(day, selectedDay),
        ),
      );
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
          child: isToday
              ? _TodayDisc(child: _buildNumber(context))
              : _buildNumber(context),
        ),
        const SizedBox(height: 1),
        SizedBox.square(
          dimension: _dot,
          child: hasExpense ? _Mark(colors.key) : null,
        ),
      ],
    );
  }

  Widget _buildNumber(BuildContext context) {
    final colors = context.colors;
    return Text(
      '$day',
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        color: isToday
            ? colors.onKey
            : hasBilling
            ? colors.onCoin
            : colors.text,
        fontWeight: hasBilling || isSelected || isToday
            ? FontWeight.w700
            : FontWeight.w400,
        // 行の余白があると、丸に収めるときに数字まで縮む。
        height: isToday ? 1 : null,
        leadingDistribution: isToday ? TextLeadingDistribution.even : null,
      ),
    );
  }
}

/// 今日の印。引き落としのコインと選択中の輪が外側に見える大きさにする。
class _TodayDisc extends StatelessWidget {
  const _TodayDisc({required this.child});

  static const _size = 26.0;
  static const _padding = 2.0;

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: _size,
    height: _size,
    padding: const EdgeInsets.all(_padding),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: context.colors.key,
      shape: BoxShape.circle,
      // ダークの緑とコインは明るさが近く、すき間が無いと色でしか見分けられない。
      border: Border.all(
        color: context.colors.surface,
        strokeAlign: BorderSide.strokeAlignOutside,
      ),
    ),
    child: FittedBox(fit: BoxFit.scaleDown, child: child),
  );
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
          Text(context.l10n.commonBilling, style: style),
          const SizedBox(width: 10),
          SizedBox.square(dimension: 6, child: _Mark(colors.key)),
          Text(context.l10n.commonExpense, style: style),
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
