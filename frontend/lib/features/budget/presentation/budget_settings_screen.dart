import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:subslife/core/format/amount_format.dart';
import 'package:subslife/core/widgets/hero_scaffold.dart';
import 'package:subslife/core/widgets/list_row.dart';
import 'package:subslife/core/widgets/result_snack_bar.dart';
import 'package:subslife/core/widgets/section_card.dart';
import 'package:subslife/core/widgets/yen_text.dart';
import 'package:subslife/features/budget/presentation/budget_settings_view_model.dart';
import 'package:subslife/features/budget/presentation/widgets/budget_amount_panel.dart';
import 'package:subslife/features/budget/presentation/widgets/budget_warning_field.dart';

class BudgetSettingsScreen extends StatelessWidget {
  const BudgetSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => BudgetSettingsViewModel(repository: context.read()),
    child: const _BudgetSettingsView(),
  );
}

class _BudgetSettingsView extends StatefulWidget {
  const _BudgetSettingsView();

  @override
  State<_BudgetSettingsView> createState() => _BudgetSettingsViewState();
}

class _BudgetSettingsViewState extends State<_BudgetSettingsView> {
  static const _presets = [
    (label: '節約志向', amount: 50000.0, icon: Icons.savings_outlined),
    (label: 'バランス型', amount: 100000.0, icon: Icons.balance_outlined),
    (label: '余裕あり', amount: 150000.0, icon: Icons.trending_up_outlined),
    (label: 'プレミアム', amount: 200000.0, icon: Icons.star_outline_rounded),
  ];

  late final _budgetInput = TextEditingController(
    text: formatAmount(context.read<BudgetSettingsViewModel>().monthlyBudget),
  );

  @override
  void dispose() {
    _budgetInput.dispose();
    super.dispose();
  }

  Future<void> _save(BudgetSettingsViewModel viewModel) async {
    final budget = viewModel.parseBudget(_budgetInput.text);
    if (budget == null) {
      _showResult('有効な金額を入力してください', isSuccess: false);
      return;
    }
    try {
      await viewModel.saveBudget(budget);
      _showResult('予算を更新しました', isSuccess: true);
    } on Object catch (error) {
      _showResult('予算の保存に失敗しました: $error', isSuccess: false);
    }
  }

  void _cancel(BudgetSettingsViewModel viewModel) {
    _budgetInput.text = formatAmount(viewModel.monthlyBudget);
    viewModel.cancelEditing();
  }

  void _applyPreset(BudgetSettingsViewModel viewModel, double amount) {
    unawaited(viewModel.applyPreset(amount));
    _budgetInput.text = formatAmount(amount);
  }

  void _showResult(String message, {required bool isSuccess}) {
    if (!mounted) return;
    showResult(context, message, isSuccess: isSuccess);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<BudgetSettingsViewModel>();
    return HeroScaffold(
      title: '予算設定',
      hero: BudgetAmountPanel(
        monthlyBudget: viewModel.monthlyBudget,
        isEditing: viewModel.isEditing,
        inputController: _budgetInput,
        onEdit: viewModel.startEditing,
        onCancel: () => _cancel(viewModel),
        onSave: () => _save(viewModel),
      ),
      slivers: [
        SliverList.list(
          children: [
            const SectionTitle('よく使う金額'),
            SectionCard(
              children: [
                for (final preset in _presets) _buildPreset(viewModel, preset),
              ],
            ),
            const SectionTitle('お知らせ'),
            SectionCard(
              children: [
                SwitchListTile(
                  title: const Text('予算通知'),
                  subtitle: const Text('予算に近づいた時に通知'),
                  value: viewModel.isNotificationEnabled,
                  onChanged: viewModel.setNotificationEnabled,
                ),
                BudgetWarningField(
                  threshold: viewModel.warningThreshold,
                  onChanged: viewModel.previewWarningThreshold,
                  onDecided: viewModel.saveWarningThreshold,
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPreset(
    BudgetSettingsViewModel viewModel,
    ({String label, double amount, IconData icon}) preset,
  ) {
    final isSelected = preset.amount == viewModel.monthlyBudget;
    return MergeSemantics(
      child: Semantics(
        selected: isSelected,
        child: ListRow(
          leading: RowCircle.icon(
            isSelected ? Icons.check_rounded : preset.icon,
          ),
          title: preset.label,
          trailing: YenText(preset.amount),
          onTap: () => _applyPreset(viewModel, preset.amount),
        ),
      ),
    );
  }
}
