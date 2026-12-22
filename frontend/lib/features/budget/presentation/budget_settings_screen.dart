import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:subslife/core/format/amount_format.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/result_snack_bar.dart';
import 'package:subslife/features/budget/presentation/budget_settings_view_model.dart';
import 'package:subslife/features/budget/presentation/widgets/budget_alert_card.dart';
import 'package:subslife/features/budget/presentation/widgets/budget_amount_card.dart';
import 'package:subslife/features/budget/presentation/widgets/budget_preset_card.dart';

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

class _BudgetSettingsViewState extends State<_BudgetSettingsView>
    with SingleTickerProviderStateMixin {
  final _budgetInput = TextEditingController();
  late final AnimationController _entrance;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final viewModel = context.read<BudgetSettingsViewModel>();
      _budgetInput.text = formatAmount(viewModel.monthlyBudget);
      viewModel.restoreWarningThreshold();
      unawaited(_entrance.forward());
    });
  }

  @override
  void dispose() {
    _entrance.dispose();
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
    ScaffoldMessenger.of(context).showSnackBar(
      resultSnackBar(message, isSuccess: isSuccess, borderRadius: 10),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<BudgetSettingsViewModel>();
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          const _BudgetAppBar(),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList.list(
              children: [
                _RiseIn(
                  entrance: _entrance,
                  child: _buildAmountCard(viewModel),
                ),
                const SizedBox(height: 24),
                BudgetAlertCard(
                  isNotificationEnabled: viewModel.isNotificationEnabled,
                  onNotificationChanged: viewModel.setNotificationEnabled,
                  warningThreshold: viewModel.warningThreshold,
                  onThresholdChanged: viewModel.previewWarningThreshold,
                  onThresholdDecided: viewModel.saveWarningThreshold,
                ),
                const SizedBox(height: 24),
                BudgetPresetCard(
                  monthlyBudget: viewModel.monthlyBudget,
                  onSelected: (amount) => _applyPreset(viewModel, amount),
                ),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmountCard(BudgetSettingsViewModel viewModel) =>
      BudgetAmountCard(
        monthlyBudget: viewModel.monthlyBudget,
        isEditing: viewModel.isEditing,
        inputController: _budgetInput,
        onEdit: viewModel.startEditing,
        onCancel: () => _cancel(viewModel),
        onSave: () => _save(viewModel),
      );
}

class _BudgetAppBar extends StatelessWidget {
  const _BudgetAppBar();

  @override
  Widget build(BuildContext context) => SliverAppBar(
    expandedHeight: 120,
    pinned: true,
    backgroundColor: AppColors.primary,
    elevation: 0,
    flexibleSpace: FlexibleSpaceBar(
      title: const Text(
        '予算設定',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      background: Container(
        decoration: BoxDecoration(gradient: AppColors.primaryLinearGradient),
      ),
    ),
    leading: IconButton(
      onPressed: () => Navigator.pop(context),
      icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
    ),
  );
}

/// 下から浮かび上がらせる。スクロールで作り直されても再生し直さないよう、進み具合は画面が持つ。
class _RiseIn extends StatelessWidget {
  const _RiseIn({required this.entrance, required this.child});

  static const _distance = 50.0;

  final Animation<double> entrance;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: entrance,
    builder: (_, child) {
      final progress = Curves.easeOutCubic.transform(entrance.value);
      return Transform.translate(
        offset: Offset(0, _distance * (1 - progress)),
        child: Opacity(opacity: progress, child: child),
      );
    },
    child: child,
  );
}
