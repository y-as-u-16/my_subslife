import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:subslife/core/format/date_format.dart';
import 'package:subslife/core/l10n/l10n.dart';
import 'package:subslife/core/widgets/empty_state.dart';
import 'package:subslife/core/widgets/hero_scaffold.dart';
import 'package:subslife/core/widgets/hero_tiles.dart';
import 'package:subslife/core/widgets/list_row.dart';
import 'package:subslife/core/widgets/round_icon_button.dart';
import 'package:subslife/core/widgets/section_card.dart';
import 'package:subslife/core/widgets/share_row.dart';
import 'package:subslife/core/widgets/money_text.dart';
import 'package:subslife/features/currency/presentation/widgets/rate_note.dart';
import 'package:subslife/features/expense/presentation/expense_labels.dart';
import 'package:subslife/features/expense/presentation/expense_style.dart';
import 'package:subslife/features/home/presentation/home_view_model.dart';
import 'package:subslife/features/home/presentation/widgets/budget_ring.dart';
import 'package:subslife/features/home/presentation/widgets/quick_action_sheet.dart';
import 'package:subslife/features/settings/presentation/settings_screen.dart';
import 'package:subslife/features/subscription/domain/subscription_summary.dart';
import 'package:subslife/features/subscription/presentation/subscription_labels.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => HomeViewModel(
      subscriptions: context.read(),
      expenses: context.read(),
      budget: context.read(),
      currency: context.read(),
      clock: context.read(),
      dayChanges: context.read(),
    ),
    child: const _HomeView(),
  );
}

class _HomeView extends StatefulWidget {
  const _HomeView();

  @override
  State<_HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<_HomeView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<HomeViewModel>().load();
    });
  }

  void _openSettings() => unawaited(
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
    ),
  );

  void _showQuickActions() => unawaited(
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => QuickActionSheet(
        onAddSubscription: () => _openForm('/subscription-form'),
        onAddExpense: () => _openForm('/expense-form'),
      ),
    ),
  );

  void _openForm(String route) =>
      unawaited(Navigator.pushNamed(context, route));

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<HomeViewModel>();
    final l10n = context.l10n;
    return HeroScaffold(
      title: l10n.monthLabel(viewModel.month),
      actions: [
        RoundIconButton(
          icon: Icons.tune_rounded,
          label: l10n.settingsTitle,
          onPressed: _openSettings,
        ),
        RoundIconButton(
          icon: Icons.add_rounded,
          label: l10n.homeAddButton,
          onPressed: _showQuickActions,
          isPrimary: true,
        ),
      ],
      isLoading: viewModel.isLoading,
      errorMessage: viewModel.isLoadFailed ? l10n.commonLoadFailed : null,
      onRetry: viewModel.load,
      hero: _buildHero(viewModel),
      slivers: [
        SliverList.list(
          children: [
            ..._buildUpcoming(viewModel),
            ..._buildCategories(viewModel),
            ..._buildRecent(viewModel),
          ],
        ),
      ],
    );
  }

  Widget _buildHero(HomeViewModel viewModel) => Column(
    children: [
      BudgetRing(
        remaining: viewModel.remainingBudget,
        monthlyBudget: viewModel.monthlyBudget,
        progress: viewModel.budgetProgress,
        status: viewModel.budgetStatus,
      ),
      const SizedBox(height: 20),
      HeroTiles([
        (
          label: context.l10n.homeSubscriptionTotal(
            viewModel.activeSubscriptionCount,
          ),
          amount: viewModel.subscriptionTotal.money,
        ),
        (
          label: context.l10n.homeExpenseTotal(viewModel.expenseCount),
          amount: viewModel.expenseTotal,
        ),
      ]),
      RateNote(viewModel.subscriptionTotal),
    ],
  );

  List<Widget> _buildUpcoming(HomeViewModel viewModel) {
    final payments = viewModel.upcomingPayments;
    final l10n = context.l10n;
    return [
      SectionTitle(
        l10n.homeUpcomingTitle,
        note: l10n.commonCount(viewModel.upcomingCount),
      ),
      if (payments.isEmpty)
        EmptyState(
          icon: Icons.event_available_rounded,
          title: l10n.homeUpcomingEmpty,
        )
      else
        SectionCard(
          children: [
            for (final UpcomingPayment(:subscription, :date, :daysUntil)
                in payments)
              ListRow(
                leading: RowCircle.billingDay(date.day),
                title: subscription.name,
                subtitle: l10n.commonDotJoined(
                  subscription.category.label(l10n),
                  daysUntil == 0
                      ? l10n.homeDueToday
                      : l10n.homeDaysLeft(daysUntil),
                ),
                trailing: RowMoney(
                  subscription.charge,
                  converted: viewModel.convertedChargeOf(subscription),
                ),
              ),
          ],
        ),
    ];
  }

  List<Widget> _buildCategories(HomeViewModel viewModel) {
    final categories = viewModel.topCategories;
    if (categories.isEmpty) return const [];
    return [
      SectionTitle(context.l10n.homeCategoriesTitle),
      SectionCard(
        children: [
          for (final CategoryShare(:category, :amount, :ratio) in categories)
            ShareRow(
              icon: category.icon,
              label: category.label(context.l10n),
              amount: amount,
              ratio: ratio,
            ),
        ],
      ),
    ];
  }

  List<Widget> _buildRecent(HomeViewModel viewModel) {
    final expenses = viewModel.recentExpenses;
    final l10n = context.l10n;
    return [
      SectionTitle(l10n.homeRecentTitle),
      if (expenses.isEmpty)
        EmptyState(
          icon: Icons.receipt_long_outlined,
          title: l10n.homeRecentEmpty,
          description: l10n.homeRecentEmptyHint,
        )
      else
        SectionCard(
          children: [
            for (final expense in expenses)
              ListRow(
                leading: RowCircle.icon(expense.category.icon),
                title: expense.description,
                subtitle: l10n.weekdayDateLabel(expense.date),
                trailing: MoneyText(viewModel.amountOf(expense)),
              ),
          ],
        ),
    ];
  }
}
