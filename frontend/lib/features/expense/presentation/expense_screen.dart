import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/count_badge.dart';
import 'package:subslife/core/widgets/delete_confirmation_dialog.dart';
import 'package:subslife/core/widgets/detail_sheet.dart';
import 'package:subslife/core/widgets/empty_state.dart';
import 'package:subslife/core/widgets/error_card.dart';
import 'package:subslife/core/widgets/loading_card.dart';
import 'package:subslife/core/widgets/neumorphic_container.dart';
import 'package:subslife/core/widgets/result_snack_bar.dart';
import 'package:subslife/core/widgets/screen_entrance.dart';
import 'package:subslife/core/widgets/screen_title.dart';
import 'package:subslife/core/widgets/section_heading.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/features/expense/presentation/expense_form_screen.dart';
import 'package:subslife/features/expense/presentation/expense_list_view_model.dart';
import 'package:subslife/features/expense/presentation/widgets/expense_card.dart';
import 'package:subslife/features/expense/presentation/widgets/expense_detail_sheet.dart';
import 'package:subslife/features/expense/presentation/widgets/month_selector.dart';
import 'package:subslife/features/expense/presentation/widgets/monthly_summary_card.dart';

class ExpenseScreen extends StatelessWidget {
  const ExpenseScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) =>
        ExpenseListViewModel(repository: context.read(), clock: context.read()),
    child: const _ExpenseView(),
  );
}

class _ExpenseView extends StatefulWidget {
  const _ExpenseView();

  @override
  State<_ExpenseView> createState() => _ExpenseViewState();
}

class _ExpenseViewState extends State<_ExpenseView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(context.read<ExpenseListViewModel>().load());
    });
  }

  Future<void> _pickMonth(ExpenseListViewModel viewModel) async {
    final date = await showDatePicker(
      context: context,
      initialDate: viewModel.selectedMonth,
      firstDate: DateTime(2020),
      lastDate: viewModel.lastSelectableDate,
      locale: const Locale('ja', 'JP'),
    );
    if (date != null) viewModel.selectMonth(date);
  }

  void _showDetails(ExpenseEntry expense) {
    if (expense.isSubscription) return;
    unawaited(
      DetailSheet.show(
        context,
        builder: (_) => ExpenseDetailSheet(
          expense: expense,
          onEdit: () => _edit(expense),
          onDelete: () => _delete(expense),
        ),
      ),
    );
  }

  void _edit(ExpenseEntry expense) => unawaited(
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ExpenseFormScreen(expense: expense),
      ),
    ),
  );

  Future<void> _delete(ExpenseEntry expense) async {
    final viewModel = context.read<ExpenseListViewModel>();
    final isConfirmed = await confirmDelete(
      context,
      message: '${expense.description} を削除しますか？',
      backgroundColor: AppColors.background,
      borderRadius: 24,
      deleteFontWeight: null,
    );
    if (!isConfirmed) return;

    await viewModel.delete(expense);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(resultSnackBar('支出を削除しました', isSuccess: true));
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    );
    final viewModel = context.watch<ExpenseListViewModel>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: ScreenEntrance(
        fadeDuration: const Duration(milliseconds: 600),
        placeholder: _buildPlaceholder(viewModel),
        builder: (_) => _buildContent(viewModel),
      ),
    );
  }

  Widget? _buildPlaceholder(ExpenseListViewModel viewModel) {
    if (viewModel.isLoading) return const LoadingCard();
    final errorMessage = viewModel.errorMessage;
    if (errorMessage == null) return null;
    return ErrorCard(message: errorMessage, onRetry: viewModel.retry);
  }

  Widget _buildContent(ExpenseListViewModel viewModel) {
    final expenses = viewModel.monthlyExpenses;
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(child: _buildHeader(viewModel)),
        SliverPadding(
          padding: const EdgeInsets.all(20),
          sliver: SliverToBoxAdapter(child: _buildSummary(viewModel)),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverToBoxAdapter(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SectionHeading('支出一覧'),
                CountBadge(expenses.length),
              ],
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 16)),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: expenses.isEmpty
              ? _buildEmptyState()
              : SliverList.builder(
                  itemCount: expenses.length,
                  itemBuilder: (_, index) => ExpenseCard(
                    expense: expenses[index],
                    onTap: () => _showDetails(expenses[index]),
                  ),
                ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }

  Widget _buildHeader(ExpenseListViewModel viewModel) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const ScreenTitle(title: '家計簿', subtitle: '支出を管理'),
          NeumorphicIconButton(
            icon: Icons.calendar_month,
            onPressed: () => _pickMonth(viewModel),
          ),
        ],
      ),
    ),
  );

  Widget _buildSummary(ExpenseListViewModel viewModel) => MonthlySummaryCard(
    monthSelector: MonthSelector(
      month: viewModel.selectedMonth,
      onPrevious: viewModel.showPreviousMonth,
      onNext: viewModel.showNextMonth,
    ),
    total: viewModel.monthlyTotal,
    subscriptionCount: viewModel.subscriptionCount,
    manualCount: viewModel.manualCount,
  );

  Widget _buildEmptyState() => const SliverPadding(
    padding: EdgeInsets.symmetric(vertical: 20),
    sliver: SliverToBoxAdapter(
      child: EmptyState(
        icon: Icons.account_balance_wallet_outlined,
        title: '支出データがありません',
        description: 'ホーム画面から支出を追加してください',
      ),
    ),
  );
}
