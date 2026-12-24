import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:subslife/core/widgets/empty_state.dart';
import 'package:subslife/core/widgets/hero_scaffold.dart';
import 'package:subslife/core/widgets/hero_tiles.dart';
import 'package:subslife/core/widgets/list_row.dart';
import 'package:subslife/core/widgets/round_icon_button.dart';
import 'package:subslife/core/widgets/section_card.dart';
import 'package:subslife/core/widgets/share_row.dart';
import 'package:subslife/core/widgets/yen_text.dart';
import 'package:subslife/features/budget/presentation/budget_settings_screen.dart';
import 'package:subslife/features/expense/presentation/expense_style.dart';
import 'package:subslife/features/home/presentation/home_view_model.dart';
import 'package:subslife/features/home/presentation/widgets/budget_ring.dart';
import 'package:subslife/features/home/presentation/widgets/quick_action_sheet.dart';
import 'package:subslife/features/subscription/domain/subscription_summary.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => HomeViewModel(
      subscriptions: context.read(),
      expenses: context.read(),
      budget: context.read(),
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

  void _openBudgetSettings() => unawaited(
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => const BudgetSettingsScreen()),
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
    return HeroScaffold(
      title: DateFormat('M月').format(viewModel.month),
      actions: [
        RoundIconButton(
          icon: Icons.tune_rounded,
          label: '予算設定',
          onPressed: _openBudgetSettings,
        ),
        RoundIconButton(
          icon: Icons.add_rounded,
          label: '追加',
          onPressed: _showQuickActions,
          isPrimary: true,
        ),
      ],
      isLoading: viewModel.isLoading,
      errorMessage: viewModel.isLoadFailed ? '記録を読み込めませんでした' : null,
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
          label: 'サブスク・${viewModel.activeSubscriptionCount}件',
          amount: viewModel.subscriptionTotal,
        ),
        (
          label: '支出・${viewModel.expenseCount}件',
          amount: viewModel.expenseTotal,
        ),
      ]),
    ],
  );

  List<Widget> _buildUpcoming(HomeViewModel viewModel) {
    final payments = viewModel.upcomingPayments;
    return [
      SectionTitle('もうすぐ引き落とし', note: '${viewModel.upcomingCount}件'),
      if (payments.isEmpty)
        const EmptyState(
          icon: Icons.event_available_rounded,
          title: '1週間以内の引き落としはありません',
        )
      else
        SectionCard(
          children: [
            for (final UpcomingPayment(:subscription, :date, :daysUntil)
                in payments)
              ListRow(
                leading: RowCircle.billingDay(date.day),
                title: subscription.name,
                subtitle:
                    '${subscription.category.displayName}・'
                    '${daysUntil == 0 ? '今日' : 'あと$daysUntil日'}',
                trailing: YenText(subscription.price),
              ),
          ],
        ),
    ];
  }

  List<Widget> _buildCategories(HomeViewModel viewModel) {
    final categories = viewModel.topCategories;
    if (categories.isEmpty) return const [];
    return [
      const SectionTitle('カテゴリ別の支出'),
      SectionCard(
        children: [
          for (final CategoryShare(:category, :amount, :ratio) in categories)
            ShareRow(
              icon: category.icon,
              label: category.displayName,
              amount: amount,
              ratio: ratio,
            ),
        ],
      ),
    ];
  }

  List<Widget> _buildRecent(HomeViewModel viewModel) {
    final expenses = viewModel.recentExpenses;
    return [
      const SectionTitle('最近の支出'),
      if (expenses.isEmpty)
        const EmptyState(
          icon: Icons.receipt_long_outlined,
          title: '今月の支出はまだありません',
          description: '右上の＋から記録できます',
        )
      else
        SectionCard(
          children: [
            for (final expense in expenses)
              ListRow(
                leading: RowCircle.icon(expense.category.icon),
                title: expense.description,
                subtitle: DateFormat('M月d日(E)', 'ja').format(expense.date),
                trailing: YenText(expense.amount),
              ),
          ],
        ),
    ];
  }
}
