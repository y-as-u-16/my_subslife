import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:subslife/core/format/date_format.dart';
import 'package:subslife/core/l10n/l10n.dart';
import 'package:subslife/core/widgets/delete_confirmation_dialog.dart';
import 'package:subslife/core/widgets/detail_sheet.dart';
import 'package:subslife/core/widgets/empty_state.dart';
import 'package:subslife/core/widgets/hero_scaffold.dart';
import 'package:subslife/core/widgets/list_row.dart';
import 'package:subslife/core/widgets/result_snack_bar.dart';
import 'package:subslife/core/widgets/round_icon_button.dart';
import 'package:subslife/core/widgets/section_card.dart';
import 'package:subslife/core/widgets/money_text.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/features/expense/presentation/expense_form_screen.dart';
import 'package:subslife/features/expense/presentation/expense_labels.dart';
import 'package:subslife/features/expense/presentation/expense_list_view_model.dart';
import 'package:subslife/features/expense/presentation/expense_style.dart';
import 'package:subslife/features/expense/presentation/widgets/expense_detail_sheet.dart';

class ExpenseScreen extends StatelessWidget {
  const ExpenseScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => ExpenseListViewModel(
      repository: context.read(),
      currency: context.read(),
      clock: context.read(),
      dayChanges: context.read(),
    ),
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
      firstDate: viewModel.firstSelectableDate,
      lastDate: viewModel.lastSelectableDate,
    );
    if (date != null) viewModel.selectMonth(date);
  }

  void _showDetails(ExpenseListViewModel viewModel, ExpenseEntry expense) =>
      unawaited(
        DetailSheet.show(
          context,
          builder: (_) => ExpenseDetailSheet(
            expense: expense,
            amount: viewModel.amountOf(expense),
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
      message: context.l10n.expenseDeleteConfirm(expense.description),
    );
    if (!isConfirmed) return;

    try {
      await viewModel.delete(expense);
      _showResult((l10n) => l10n.expenseDeleted, isSuccess: true);
    } on Object {
      _showResult((l10n) => l10n.expenseDeleteFailed, isSuccess: false);
    }
  }

  void _showResult(
    String Function(AppLocalizations l10n) messageOf, {
    required bool isSuccess,
  }) {
    if (!mounted) return;
    showResult(context, messageOf(context.l10n), isSuccess: isSuccess);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ExpenseListViewModel>();
    final expenses = viewModel.monthlyExpenses;
    final l10n = context.l10n;
    return HeroScaffold(
      title: l10n.yearMonthLabel(viewModel.selectedMonth),
      actions: [
        RoundIconButton(
          icon: Icons.chevron_left_rounded,
          label: l10n.commonPreviousMonth,
          onPressed: viewModel.showPreviousMonth,
        ),
        RoundIconButton(
          icon: Icons.chevron_right_rounded,
          label: l10n.commonNextMonth,
          onPressed: viewModel.showNextMonth,
        ),
        RoundIconButton(
          icon: Icons.add_rounded,
          label: l10n.expenseAddButton,
          onPressed: _openForm,
          isPrimary: true,
        ),
      ],
      isLoading: viewModel.isLoading,
      errorMessage: viewModel.isLoadFailed ? l10n.commonLoadFailed : null,
      onRetry: viewModel.load,
      hero: _buildHero(viewModel),
      slivers: [
        SliverToBoxAdapter(
          child: SectionTitle(
            l10n.expenseListTitle,
            note: l10n.commonCount(expenses.length),
          ),
        ),
        if (expenses.isEmpty)
          SliverToBoxAdapter(
            child: EmptyState(
              icon: Icons.receipt_long_outlined,
              title: l10n.expenseListEmpty,
              description: l10n.expenseListEmptyHint,
            ),
          )
        else
          SliverSectionCard(
            itemCount: expenses.length,
            itemBuilder: (_, index) => _buildRow(viewModel, expenses[index]),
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
              label: context.l10n.expenseTotal,
              value: MoneyText(
                viewModel.monthlyTotal,
                style: context.heroValueStyle,
              ),
            ),
            Text(
              context.l10n.expenseBreakdown(
                viewModel.manualCount,
                viewModel.subscriptionCount,
              ),
              style: context.heroLabelStyle,
            ),
          ],
        ),
      ),
      RoundIconButton(
        icon: Icons.calendar_month_rounded,
        label: context.l10n.expensePickMonth,
        onPressed: () => _pickMonth(viewModel),
      ),
    ],
  );

  Widget _buildRow(ExpenseListViewModel viewModel, ExpenseEntry expense) {
    final isSubscription = expense.isSubscription;
    final l10n = context.l10n;
    final kind = isSubscription
        ? ExpenseCategory.subscription
        : expense.category;
    return ListRow(
      leading: RowCircle.icon(kind.icon),
      title: expense.description,
      subtitle: l10n.commonDotJoined(
        kind.label(l10n),
        l10n.weekdayDateLabel(expense.date),
      ),
      trailing: MoneyText(viewModel.amountOf(expense)),
      onTap: isSubscription ? null : () => _showDetails(viewModel, expense),
    );
  }
}
