import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/time/app_start.dart';
import 'package:subslife/core/widgets/loading_card.dart';
import 'package:subslife/core/widgets/neumorphic_container.dart';
import 'package:subslife/core/widgets/screen_entrance.dart';
import 'package:subslife/features/budget/presentation/budget_settings_screen.dart';
import 'package:subslife/features/home/presentation/home_view_model.dart';
import 'package:subslife/features/home/presentation/widgets/category_section.dart';
import 'package:subslife/features/home/presentation/widgets/home_header.dart';
import 'package:subslife/features/home/presentation/widgets/monthly_total_card.dart';
import 'package:subslife/features/home/presentation/widgets/overview_section.dart';
import 'package:subslife/features/home/presentation/widgets/quick_action_sheet.dart';
import 'package:subslife/features/home/presentation/widgets/recent_expenses_section.dart';
import 'package:subslife/features/home/presentation/widgets/schedule_section.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => HomeViewModel(
      subscriptions: context.read(),
      expenses: context.read(),
      budget: context.read(),
      clock: context.read(),
      startedAt: context.read<AppStart>().time,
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
      backgroundColor: Colors.transparent,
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
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    );
    final viewModel = context.watch<HomeViewModel>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: ScreenEntrance(
        fadeDuration: const Duration(milliseconds: 800),
        slideDuration: const Duration(milliseconds: 600),
        placeholder: viewModel.isLoading ? const LoadingCard() : null,
        builder: (_) => _buildContent(viewModel),
      ),
      floatingActionButton: NeumorphicButton(
        onPressed: _showQuickActions,
        isCircle: true,
        width: 64,
        height: 64,
        gradient: AppColors.primaryGradient,
        padding: EdgeInsets.zero,
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 32),
      ),
    );
  }

  Widget _buildContent(HomeViewModel viewModel) => CustomScrollView(
    primary: false,
    physics: const BouncingScrollPhysics(),
    slivers: [
      SliverToBoxAdapter(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HomeHeader(
                  greeting: viewModel.greeting,
                  onOpenBudgetSettings: _openBudgetSettings,
                ),
                const SizedBox(height: 32),
                MonthlyTotalCard(
                  total: viewModel.total,
                  monthlyBudget: viewModel.monthlyBudget,
                  budgetProgress: viewModel.budgetProgress,
                  budgetStatus: viewModel.budgetStatus,
                  subscriptionCount: viewModel.activeSubscriptionCount,
                  expenseCount: viewModel.expenseCount,
                ),
              ],
            ),
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 100),
        sliver: SliverToBoxAdapter(child: _buildSections(viewModel)),
      ),
    ],
  );

  Widget _buildSections(HomeViewModel viewModel) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      OverviewSection(
        subscriptionTotal: viewModel.subscriptionTotal,
        expenseTotal: viewModel.expenseTotal,
        yearlySubscriptionTotal: viewModel.yearlySubscriptionTotal,
      ),
      const SizedBox(height: 32),
      ScheduleSection(
        payments: viewModel.upcomingPayments,
        totalCount: viewModel.upcomingCount,
      ),
      const SizedBox(height: 32),
      CategorySection(categories: viewModel.topCategories),
      const SizedBox(height: 32),
      RecentExpensesSection(expenses: viewModel.recentExpenses),
    ],
  );
}
