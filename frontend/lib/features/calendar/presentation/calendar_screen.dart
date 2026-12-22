import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import 'package:subslife/features/subscription/presentation/subscription_provider.dart';
import 'package:subslife/features/expense/presentation/expense_provider.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/neumorphic_container.dart';

/// ニューモーフィズムデザインのカレンダー画面
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

// カレンダーイベントを統合した構造体
class CalendarEvent {
  final String id;
  final String title;
  final double amount;
  final DateTime date;
  final EventType type;
  final dynamic data;

  CalendarEvent({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.type,
    required this.data,
  });
}

enum EventType { subscription, expense }

class _CalendarScreenState extends State<CalendarScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late final ValueNotifier<List<CalendarEvent>> _selectedEvents;

  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  final NumberFormat _currencyFormat = NumberFormat('#,###');

  @override
  void initState() {
    super.initState();
    _selectedDay = DateTime.now();
    _selectedEvents = ValueNotifier(_getEventsForDay(_selectedDay!));

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fadeController.forward();
    });
  }

  @override
  void dispose() {
    _selectedEvents.dispose();
    _fadeController.stop();
    _fadeController.dispose();
    super.dispose();
  }

  List<CalendarEvent> _getEventsForDay(DateTime day) {
    final events = <CalendarEvent>[];

    final subscriptions = context
        .read<SubscriptionProvider>()
        .activeSubscriptions;
    for (final subscription in subscriptions) {
      if (isSameDay(subscription.nextBillingDate, day) ||
          _isRecurringPaymentDay(subscription, day)) {
        events.add(
          CalendarEvent(
            id: subscription.id,
            title: subscription.name,
            amount: subscription.price,
            date: day,
            type: EventType.subscription,
            data: subscription,
          ),
        );
      }
    }

    final expenses = context.read<ExpenseProvider>().expenses;
    for (final expense in expenses) {
      if (isSameDay(expense.date, day)) {
        events.add(
          CalendarEvent(
            id: expense.id,
            title: expense.description,
            amount: expense.amount,
            date: expense.date,
            type: EventType.expense,
            data: expense,
          ),
        );
      }
    }

    events.sort((a, b) => a.date.compareTo(b.date));

    return events;
  }

  bool _isRecurringPaymentDay(Subscription subscription, DateTime day) {
    final startDate = subscription.startDate;

    if (day.isBefore(startDate)) return false;

    switch (subscription.billingCycle) {
      case BillingCycle.monthly:
        return day.day == startDate.day;
      case BillingCycle.yearly:
        return day.day == startDate.day && day.month == startDate.month;
      case BillingCycle.custom:
        if (subscription.customCycleDays != null) {
          final daysDiff = day.difference(startDate).inDays;
          return daysDiff > 0 && daysDiff % subscription.customCycleDays! == 0;
        }
        return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Consumer2<SubscriptionProvider, ExpenseProvider>(
        builder: (context, subscriptionProvider, expenseProvider, child) {
          if (subscriptionProvider.isLoading || expenseProvider.isLoading) {
            return _buildLoadingState();
          }

          return FadeTransition(
            opacity: _fadeAnimation,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // ヘッダー
                SliverToBoxAdapter(child: _buildHeader()),

                // サマリーカード
                SliverToBoxAdapter(
                  child: _buildSummaryCard(
                    subscriptionProvider,
                    expenseProvider,
                  ),
                ),

                // カレンダー
                SliverToBoxAdapter(child: _buildCalendar()),

                // 選択日のイベント
                SliverToBoxAdapter(
                  child: ValueListenableBuilder<List<CalendarEvent>>(
                    valueListenable: _selectedEvents,
                    builder: (context, value, _) {
                      return _buildEventList(value);
                    },
                  ),
                ),

                // 下部余白
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
          );
        },
      ),
    );
  }

  /// ヘッダー
  Widget _buildHeader() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '支払いカレンダー',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  '予定と支出を確認',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            NeumorphicIconButton(
              icon: Icons.today,
              onPressed: () {
                setState(() {
                  _focusedDay = DateTime.now();
                  _selectedDay = DateTime.now();
                  _selectedEvents.value = _getEventsForDay(_selectedDay!);
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  /// サマリーカード
  Widget _buildSummaryCard(
    SubscriptionProvider subscriptionProvider,
    ExpenseProvider expenseProvider,
  ) {
    final today = DateTime.now();
    final thisMonth = DateTime(today.year, today.month);
    final nextMonth = DateTime(today.year, today.month + 1);

    final thisMonthSubscriptions = subscriptionProvider.activeSubscriptions
        .where(
          (sub) =>
              sub.nextBillingDate.isAfter(thisMonth) &&
              sub.nextBillingDate.isBefore(nextMonth),
        )
        .toList();

    final thisMonthExpenses = expenseProvider.getExpensesForMonth(thisMonth);

    final totalPayments =
        thisMonthSubscriptions.length + thisMonthExpenses.length;
    final totalAmount =
        thisMonthSubscriptions.fold(0.0, (sum, sub) => sum + sub.price) +
        thisMonthExpenses.fold(0.0, (sum, exp) => sum + exp.amount);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: NeumorphicContainer(
        padding: const EdgeInsets.all(20),
        borderRadius: 24,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildSummaryItem(
              '今月の支払い',
              '$totalPayments件',
              AppColors.primary,
              Icons.receipt_long_outlined,
            ),
            Container(width: 1, height: 40, color: AppColors.border),
            _buildSummaryItem(
              '今月の金額',
              '¥${_currencyFormat.format(totalAmount.round())}',
              AppColors.accent,
              Icons.payments_outlined,
            ),
            Container(width: 1, height: 40, color: AppColors.border),
            _buildSummaryItem(
              '選択日',
              DateFormat('M/d').format(_selectedDay ?? DateTime.now()),
              AppColors.secondary,
              Icons.calendar_today_outlined,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(
    String label,
    String value,
    Color color,
    IconData icon,
  ) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  /// カレンダー
  Widget _buildCalendar() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: NeumorphicContainer(
        padding: const EdgeInsets.all(16),
        borderRadius: 24,
        child: TableCalendar<CalendarEvent>(
          firstDay: DateTime.utc(2020, 1, 1),
          lastDay: DateTime.utc(2030, 12, 31),
          focusedDay: _focusedDay,
          calendarFormat: _calendarFormat,
          eventLoader: _getEventsForDay,
          startingDayOfWeek: StartingDayOfWeek.monday,
          locale: 'ja_JP',
          calendarStyle: CalendarStyle(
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
          ),
          headerStyle: HeaderStyle(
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
            leftChevronIcon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                boxShadow: AppColors.neumorphicSoft,
              ),
              child: const Icon(
                Icons.chevron_left,
                color: AppColors.textSecondary,
                size: 20,
              ),
            ),
            rightChevronIcon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                boxShadow: AppColors.neumorphicSoft,
              ),
              child: const Icon(
                Icons.chevron_right,
                color: AppColors.textSecondary,
                size: 20,
              ),
            ),
          ),
          daysOfWeekStyle: const DaysOfWeekStyle(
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
          ),
          onDaySelected: (selectedDay, focusedDay) {
            if (!isSameDay(_selectedDay, selectedDay)) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
                _selectedEvents.value = _getEventsForDay(selectedDay);
              });
            }
          },
          onFormatChanged: (format) {
            if (_calendarFormat != format) {
              setState(() {
                _calendarFormat = format;
              });
            }
          },
          onPageChanged: (focusedDay) {
            _focusedDay = focusedDay;
          },
          selectedDayPredicate: (day) {
            return isSameDay(_selectedDay, day);
          },
        ),
      ),
    );
  }

  /// イベントリスト
  Widget _buildEventList(List<CalendarEvent> events) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${DateFormat('M/d (E)', 'ja').format(_selectedDay ?? DateTime.now())} の予定',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${events.length}件',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (events.isEmpty)
            NeumorphicContainer(
              padding: const EdgeInsets.all(32),
              borderRadius: 20,
              type: NeumorphicType.concave,
              child: Center(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.successContainer,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.event_available,
                        color: AppColors.success,
                        size: 32,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      '選択した日に支払いはありません',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ...events.map((event) => _buildEventCard(event)),
        ],
      ),
    );
  }

  /// イベントカード
  Widget _buildEventCard(CalendarEvent event) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: NeumorphicCard(
        padding: const EdgeInsets.all(16),
        onTap: () => _showEventDetails(event),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _getEventColor(event).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                _getEventIcon(event),
                color: _getEventColor(event),
                size: 22,
              ),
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
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _getEventCategoryName(event),
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        event.type == EventType.subscription ? '定期' : '支出',
                        style: TextStyle(
                          fontSize: 11,
                          color: _getEventColor(event),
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
                  '¥${_currencyFormat.format(event.amount.round())}',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: _getEventColor(event),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  event.type == EventType.subscription ? '支払日' : '記録',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// ローディング状態
  Widget _buildLoadingState() {
    return Center(
      child: NeumorphicContainer(
        padding: const EdgeInsets.all(24),
        borderRadius: 20,
        child: const CircularProgressIndicator(
          color: AppColors.primary,
          strokeWidth: 3,
        ),
      ),
    );
  }

  Color _getEventColor(CalendarEvent event) {
    if (event.type == EventType.subscription) {
      final subscription = event.data as Subscription;
      return _getCategoryColor(subscription.category);
    } else {
      final expense = event.data as ExpenseEntry;
      return _getExpenseCategoryColor(expense.category);
    }
  }

  IconData _getEventIcon(CalendarEvent event) {
    if (event.type == EventType.subscription) {
      final subscription = event.data as Subscription;
      return _getCategoryIcon(subscription.category);
    } else {
      final expense = event.data as ExpenseEntry;
      return _getExpenseCategoryIcon(expense.category);
    }
  }

  String _getEventCategoryName(CalendarEvent event) {
    if (event.type == EventType.subscription) {
      final subscription = event.data as Subscription;
      return subscription.category.displayName;
    } else {
      final expense = event.data as ExpenseEntry;
      return expense.category.displayName;
    }
  }

  void _showEventDetails(CalendarEvent event) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(28),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.textTertiary,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _getEventColor(event).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  _getEventIcon(event),
                  color: _getEventColor(event),
                  size: 32,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                event.title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '¥${_currencyFormat.format(event.amount.round())}',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: _getEventColor(event),
                ),
              ),
              const SizedBox(height: 24),
              NeumorphicContainer(
                padding: const EdgeInsets.all(20),
                borderRadius: 20,
                child: Column(
                  children: [
                    _buildDetailRow('カテゴリ', _getEventCategoryName(event)),
                    const Divider(height: 24, color: AppColors.border),
                    _buildDetailRow(
                      '種類',
                      event.type == EventType.subscription
                          ? 'サブスクリプション'
                          : '手入力支出',
                    ),
                    const Divider(height: 24, color: AppColors.border),
                    _buildDetailRow(
                      '日付',
                      DateFormat('yyyy/M/d').format(event.date),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              NeumorphicButton(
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
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Color _getExpenseCategoryColor(ExpenseCategory category) {
    switch (category) {
      case ExpenseCategory.food:
        return AppColors.categoryFood;
      case ExpenseCategory.transport:
        return AppColors.categoryTransport;
      case ExpenseCategory.entertainment:
        return AppColors.categoryEntertainment;
      case ExpenseCategory.shopping:
        return AppColors.categoryOther;
      case ExpenseCategory.utility:
        return AppColors.categoryHealth;
      case ExpenseCategory.medical:
        return AppColors.categoryHealth;
      case ExpenseCategory.education:
        return AppColors.categoryEducation;
      case ExpenseCategory.subscription:
        return AppColors.primary;
      case ExpenseCategory.other:
        return AppColors.categoryOther;
    }
  }

  IconData _getExpenseCategoryIcon(ExpenseCategory category) {
    switch (category) {
      case ExpenseCategory.food:
        return Icons.restaurant_outlined;
      case ExpenseCategory.transport:
        return Icons.directions_car_outlined;
      case ExpenseCategory.entertainment:
        return Icons.movie_outlined;
      case ExpenseCategory.shopping:
        return Icons.shopping_bag_outlined;
      case ExpenseCategory.utility:
        return Icons.flash_on_outlined;
      case ExpenseCategory.medical:
        return Icons.local_hospital_outlined;
      case ExpenseCategory.education:
        return Icons.school_outlined;
      case ExpenseCategory.subscription:
        return Icons.subscriptions_outlined;
      case ExpenseCategory.other:
        return Icons.more_horiz_outlined;
    }
  }

  Color _getCategoryColor(SubscriptionCategory category) {
    switch (category) {
      case SubscriptionCategory.entertainment:
        return AppColors.categoryEntertainment;
      case SubscriptionCategory.work:
        return AppColors.categoryWork;
      case SubscriptionCategory.lifestyle:
        return AppColors.categoryLifestyle;
      case SubscriptionCategory.education:
        return AppColors.categoryEducation;
      case SubscriptionCategory.health:
        return AppColors.categoryHealth;
      case SubscriptionCategory.other:
        return AppColors.categoryOther;
    }
  }

  IconData _getCategoryIcon(SubscriptionCategory category) {
    switch (category) {
      case SubscriptionCategory.entertainment:
        return Icons.play_circle_outline;
      case SubscriptionCategory.work:
        return Icons.work_outline;
      case SubscriptionCategory.lifestyle:
        return Icons.home_outlined;
      case SubscriptionCategory.education:
        return Icons.school_outlined;
      case SubscriptionCategory.health:
        return Icons.favorite_outline;
      case SubscriptionCategory.other:
        return Icons.more_horiz_outlined;
    }
  }
}
