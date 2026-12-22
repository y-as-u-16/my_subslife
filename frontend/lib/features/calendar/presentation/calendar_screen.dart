import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/count_badge.dart';
import 'package:subslife/core/widgets/detail_sheet.dart';
import 'package:subslife/core/widgets/empty_card.dart';
import 'package:subslife/core/widgets/loading_card.dart';
import 'package:subslife/core/widgets/neumorphic_container.dart';
import 'package:subslife/core/widgets/screen_entrance.dart';
import 'package:subslife/core/widgets/screen_title.dart';
import 'package:subslife/features/calendar/presentation/calendar_event.dart';
import 'package:subslife/features/calendar/presentation/calendar_view_model.dart';
import 'package:subslife/features/calendar/presentation/widgets/calendar_summary_card.dart';
import 'package:subslife/features/calendar/presentation/widgets/event_card.dart';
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
    ),
    child: const _CalendarView(),
  );
}

class _CalendarView extends StatelessWidget {
  const _CalendarView();

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    );
    final viewModel = context.watch<CalendarViewModel>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: ScreenEntrance(
        fadeDuration: const Duration(milliseconds: 600),
        placeholder: viewModel.isLoading ? const LoadingCard() : null,
        builder: (context) => _buildContent(context, viewModel),
      ),
    );
  }

  Widget _buildContent(BuildContext context, CalendarViewModel viewModel) =>
      CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: _buildHeader(viewModel)),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverToBoxAdapter(
              child: CalendarSummaryCard(
                paymentCount: viewModel.monthlyPaymentCount,
                paymentTotal: viewModel.monthlyPaymentTotal,
                selectedDay: viewModel.selectedDay,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverToBoxAdapter(
              child: PaymentCalendar(
                focusedDay: viewModel.focusedDay,
                selectedDay: viewModel.selectedDay,
                eventLoader: viewModel.eventsOn,
                onDaySelected: (day, focusedDay) =>
                    viewModel.selectDay(day, focusedDay: focusedDay),
                onPageChanged: viewModel.rememberFocusedDay,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
            sliver: SliverToBoxAdapter(child: _buildEvents(context, viewModel)),
          ),
        ],
      );

  Widget _buildHeader(CalendarViewModel viewModel) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const ScreenTitle(title: '支払いカレンダー', subtitle: '予定と支出を確認'),
          NeumorphicIconButton(
            icon: Icons.today,
            onPressed: viewModel.selectToday,
          ),
        ],
      ),
    ),
  );

  Widget _buildEvents(BuildContext context, CalendarViewModel viewModel) {
    final events = viewModel.selectedEvents;
    final date = DateFormat('M/d (E)', 'ja').format(viewModel.selectedDay);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '$date の予定',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            CountBadge(events.length),
          ],
        ),
        const SizedBox(height: 16),
        if (events.isEmpty)
          const EmptyCard(
            icon: Icons.event_available,
            message: '選択した日に支払いはありません',
            iconColor: AppColors.success,
            iconBackground: AppColors.successContainer,
          )
        else
          for (final event in events)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: EventCard(
                event: event,
                onTap: () => _showDetails(context, event),
              ),
            ),
      ],
    );
  }

  void _showDetails(BuildContext context, CalendarEvent event) => unawaited(
    DetailSheet.show(context, builder: (_) => EventDetailSheet(event: event)),
  );
}
