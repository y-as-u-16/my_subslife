import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:subslife/core/widgets/detail_sheet.dart';
import 'package:subslife/core/widgets/empty_state.dart';
import 'package:subslife/core/widgets/hero_scaffold.dart';
import 'package:subslife/core/widgets/list_row.dart';
import 'package:subslife/core/widgets/round_icon_button.dart';
import 'package:subslife/core/widgets/section_card.dart';
import 'package:subslife/core/widgets/yen_text.dart';
import 'package:subslife/features/calendar/presentation/calendar_event.dart';
import 'package:subslife/features/calendar/presentation/calendar_event_style.dart';
import 'package:subslife/features/calendar/presentation/calendar_view_model.dart';
import 'package:subslife/features/calendar/presentation/widgets/event_detail_sheet.dart';
import 'package:subslife/features/calendar/presentation/widgets/payment_calendar.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => CalendarViewModel(
      subscriptions: context.read(),
      expenses: context.read(),
      clock: context.read(),
      dayChanges: context.read(),
    ),
    child: const _CalendarView(),
  );
}

class _CalendarView extends StatelessWidget {
  const _CalendarView();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<CalendarViewModel>();
    final today = viewModel.today;
    return HeroScaffold(
      title: DateFormat('yyyy年M月').format(viewModel.focusedDay),
      actions: [
        RoundIconButton(
          icon: Icons.today_rounded,
          label: '今日に戻る',
          onPressed: viewModel.selectToday,
        ),
        RoundIconButton(
          icon: Icons.chevron_left_rounded,
          label: '前の月',
          onPressed: viewModel.canShowPreviousMonth
              ? viewModel.showPreviousMonth
              : null,
        ),
        RoundIconButton(
          icon: Icons.chevron_right_rounded,
          label: '次の月',
          onPressed: viewModel.canShowNextMonth
              ? viewModel.showNextMonth
              : null,
        ),
      ],
      isLoading: viewModel.isLoading,
      errorMessage: viewModel.isLoadFailed ? '記録を読み込めませんでした' : null,
      onRetry: viewModel.retry,
      hero: SizedBox(
        width: double.infinity,
        child: HeroFigure(
          label: '${today.month}月の支払い・${viewModel.monthlyPaymentCount}件',
          value: YenText(
            viewModel.monthlyPaymentTotal,
            style: context.heroValueStyle,
          ),
        ),
      ),
      slivers: [
        SliverList.list(
          children: [
            const SizedBox(height: 18),
            PaymentCalendar(
              firstDay: CalendarViewModel.firstDay,
              lastDay: CalendarViewModel.lastDay,
              focusedDay: viewModel.focusedDay,
              today: today,
              selectedDay: viewModel.selectedDay,
              eventsOn: viewModel.eventsOn,
              onDaySelected: (day, focusedDay) =>
                  viewModel.selectDay(day, focusedDay: focusedDay),
              onPageChanged: viewModel.showMonth,
            ),
            ..._buildEvents(context, viewModel),
          ],
        ),
      ],
    );
  }

  List<Widget> _buildEvents(BuildContext context, CalendarViewModel viewModel) {
    final events = viewModel.selectedEvents;
    final date = DateFormat('M月d日(E)', 'ja').format(viewModel.selectedDay);
    return [
      SectionTitle('$dateの予定', note: '${events.length}件'),
      if (events.isEmpty)
        const EmptyState(
          icon: Icons.event_available_rounded,
          title: 'この日の支払いはありません',
        )
      else
        SectionCard(
          children: [for (final event in events) _buildRow(context, event)],
        ),
    ];
  }

  Widget _buildRow(BuildContext context, CalendarEvent event) {
    final (leading, kind) = switch (event) {
      SubscriptionEvent(:final date) => (
        RowCircle.billingDay(date.day),
        '引き落とし',
      ),
      ExpenseEvent() => (RowCircle.icon(event.icon), '支出'),
    };
    return ListRow(
      leading: leading,
      title: event.title,
      subtitle: '${event.categoryName}・$kind',
      trailing: YenText(event.amount),
      onTap: () => unawaited(
        DetailSheet.show(
          context,
          builder: (_) => EventDetailSheet(event: event),
        ),
      ),
    );
  }
}
