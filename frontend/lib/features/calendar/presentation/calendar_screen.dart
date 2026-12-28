import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:subslife/core/format/date_format.dart';
import 'package:subslife/core/l10n/l10n.dart';
import 'package:subslife/core/widgets/detail_sheet.dart';
import 'package:subslife/core/widgets/empty_state.dart';
import 'package:subslife/core/widgets/hero_scaffold.dart';
import 'package:subslife/core/widgets/list_row.dart';
import 'package:subslife/core/widgets/round_icon_button.dart';
import 'package:subslife/core/widgets/section_card.dart';
import 'package:subslife/core/widgets/money_text.dart';
import 'package:subslife/features/calendar/presentation/calendar_event.dart';
import 'package:subslife/features/calendar/presentation/calendar_event_style.dart';
import 'package:subslife/features/calendar/presentation/calendar_view_model.dart';
import 'package:subslife/features/calendar/presentation/widgets/event_detail_sheet.dart';
import 'package:subslife/features/calendar/presentation/widgets/payment_calendar.dart';
import 'package:subslife/features/currency/presentation/widgets/rate_note.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => CalendarViewModel(
      subscriptions: context.read(),
      expenses: context.read(),
      currency: context.read(),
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
    final l10n = context.l10n;
    return HeroScaffold(
      title: l10n.yearMonthLabel(viewModel.focusedDay),
      actions: [
        RoundIconButton(
          icon: Icons.today_rounded,
          label: l10n.calendarBackToToday,
          onPressed: viewModel.selectToday,
        ),
        RoundIconButton(
          icon: Icons.chevron_left_rounded,
          label: l10n.commonPreviousMonth,
          onPressed: viewModel.canShowPreviousMonth
              ? viewModel.showPreviousMonth
              : null,
        ),
        RoundIconButton(
          icon: Icons.chevron_right_rounded,
          label: l10n.commonNextMonth,
          onPressed: viewModel.canShowNextMonth
              ? viewModel.showNextMonth
              : null,
        ),
      ],
      isLoading: viewModel.isLoading,
      errorMessage: viewModel.isLoadFailed ? l10n.commonLoadFailed : null,
      onRetry: viewModel.retry,
      hero: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HeroFigure(
              label: l10n.calendarMonthlyTotal(
                today,
                viewModel.monthlyPaymentCount,
              ),
              value: MoneyText(
                viewModel.monthlyPaymentTotal.money,
                style: context.heroValueStyle,
              ),
            ),
            RateNote(viewModel.monthlyPaymentTotal),
          ],
        ),
      ),
      slivers: [
        SliverList.list(
          children: [
            const SizedBox(height: 18),
            PaymentCalendar(
              firstDay: CalendarViewModel.firstDay,
              lastDay: viewModel.lastDay,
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
    final l10n = context.l10n;
    return [
      SectionTitle(
        l10n.calendarDayTitle(viewModel.selectedDay),
        note: l10n.commonCount(events.length),
      ),
      if (events.isEmpty)
        EmptyState(
          icon: Icons.event_available_rounded,
          title: l10n.calendarDayEmpty,
        )
      else
        SectionCard(
          children: [for (final event in events) _buildRow(context, event)],
        ),
    ];
  }

  Widget _buildRow(BuildContext context, CalendarEvent event) {
    final l10n = context.l10n;
    final (leading, kind) = switch (event) {
      SubscriptionEvent(:final date) => (
        RowCircle.billingDay(date.day),
        l10n.commonBilling,
      ),
      ExpenseEvent() => (RowCircle.icon(event.icon), l10n.commonExpense),
    };
    return ListRow(
      leading: leading,
      title: event.title,
      subtitle: l10n.commonDotJoined(event.categoryLabel(l10n), kind),
      trailing: RowMoney(event.amount, converted: event.converted),
      onTap: () => unawaited(
        DetailSheet.show(
          context,
          builder: (_) => EventDetailSheet(event: event),
        ),
      ),
    );
  }
}
