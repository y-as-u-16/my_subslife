import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:subslife/core/widgets/delete_confirmation_dialog.dart';
import 'package:subslife/core/widgets/detail_sheet.dart';
import 'package:subslife/core/widgets/empty_state.dart';
import 'package:subslife/core/widgets/hero_scaffold.dart';
import 'package:subslife/core/widgets/list_row.dart';
import 'package:subslife/core/widgets/result_snack_bar.dart';
import 'package:subslife/core/widgets/round_icon_button.dart';
import 'package:subslife/core/widgets/section_card.dart';
import 'package:subslife/core/widgets/yen_text.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/features/expense/presentation/expense_form_screen.dart';
import 'package:subslife/features/expense/presentation/expense_list_view_model.dart';
import 'package:subslife/features/expense/presentation/expense_style.dart';
import 'package:subslife/features/expense/presentation/widgets/expense_detail_sheet.dart';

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

  void _showDetails(ExpenseEntry expense) => unawaited(
    DetailSheet.show(
      context,
      builder: (_) => ExpenseDetailSheet(
        expense: expense,
        onEdit: () => _openForm(expense),
        onDelete: () => _delete(expense),
      ),
    ),
  );

  void _openForm([ExpenseEntry? expense]) => unawaited(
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
    );
    if (!isConfirmed) return;

    try {
      await viewModel.delete(expense);
      _showResult('支出を削除しました', isSuccess: true);
    } on Object {
      _showResult('支出を削除できませんでした。もう一度お試しください', isSuccess: false);
    }
  }

  void _showResult(String message, {required bool isSuccess}) {
    if (!mounted) return;
    showResult(context, message, isSuccess: isSuccess);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ExpenseListViewModel>();
    final expenses = viewModel.monthlyExpenses;
    return HeroScaffold(
      title: DateFormat('yyyy年M月').format(viewModel.selectedMonth),
      actions: [
        RoundIconButton(
          icon: Icons.chevron_left_rounded,
          label: '前の月',
          onPressed: viewModel.showPreviousMonth,
        ),
        RoundIconButton(
          icon: Icons.chevron_right_rounded,
          label: '次の月',
          onPressed: viewModel.showNextMonth,
        ),
        RoundIconButton(
          icon: Icons.add_rounded,
          label: '支出を追加',
          onPressed: _openForm,
          isPrimary: true,
        ),
      ],
      isLoading: viewModel.isLoading,
      errorMessage: viewModel.isLoadFailed ? '記録を読み込めませんでした' : null,
      onRetry: viewModel.load,
      hero: _buildHero(viewModel),
      slivers: [
        SliverToBoxAdapter(
          child: SectionTitle('支出一覧', note: '${expenses.length}件'),
        ),
        if (expenses.isEmpty)
          const SliverToBoxAdapter(
            child: EmptyState(
              icon: Icons.receipt_long_outlined,
              title: '支出データがありません',
              description: '右上の＋から記録できます',
            ),
          )
        else
          SliverSectionCard(
            itemCount: expenses.length,
            itemBuilder: (_, index) => _buildRow(expenses[index]),
          ),
      ],
    );
  }

  Widget _buildHero(ExpenseListViewModel viewModel) => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HeroFigure(
              label: '支出の合計',
              value: YenText(
                viewModel.monthlyTotal,
                style: context.heroValueStyle,
              ),
            ),
            Text(
              '手入力 ${viewModel.manualCount}件・'
              'サブスク ${viewModel.subscriptionCount}件',
              style: context.heroLabelStyle,
            ),
          ],
        ),
      ),
      RoundIconButton(
        icon: Icons.calendar_month_rounded,
        label: '月を選ぶ',
        onPressed: () => _pickMonth(viewModel),
      ),
    ],
  );

  Widget _buildRow(ExpenseEntry expense) {
    final isSubscription = expense.isSubscription;
    final date = DateFormat('M月d日(E)', 'ja').format(expense.date);
    final kind = isSubscription ? 'サブスク' : expense.category.displayName;
    return ListRow(
      leading: RowCircle.icon(
        isSubscription
            ? ExpenseCategory.subscription.icon
            : expense.category.icon,
      ),
      title: expense.description,
      subtitle: '$kind・$date',
      trailing: YenText(expense.amount),
      onTap: isSubscription ? null : () => _showDetails(expense),
    );
  }
}
