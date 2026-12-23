import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:subslife/core/format/amount_format.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/animated_card.dart';
import 'package:subslife/core/widgets/glass_container.dart';
import 'package:subslife/features/budget/presentation/currency_input_formatter.dart';
import 'package:subslife/features/budget/presentation/widgets/budget_panel.dart';

class BudgetAmountCard extends StatelessWidget {
  const BudgetAmountCard({
    required this.monthlyBudget,
    required this.isEditing,
    required this.inputController,
    required this.onEdit,
    required this.onCancel,
    required this.onSave,
    super.key,
  });

  final double monthlyBudget;
  final bool isEditing;
  final TextEditingController inputController;
  final VoidCallback onEdit;
  final VoidCallback onCancel;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) => AnimatedCard(
    delay: 0,
    child: GlassContainer(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primary.withValues(alpha: 0.1),
              AppColors.primaryLight.withValues(alpha: 0.05),
              Colors.white.withValues(alpha: 0.1),
            ],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTitle(),
              const SizedBox(height: 32),
              if (isEditing) ...[
                _BudgetInput(controller: inputController),
                const SizedBox(height: 16),
                _buildEditActions(),
              ] else ...[
                _CurrentBudget(monthlyBudget),
                const SizedBox(height: 24),
                SizedBox(width: double.infinity, child: _buildEditButton()),
              ],
            ],
          ),
        ),
      ),
    ),
  );

  Widget _buildTitle() => Row(
    children: [
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: AppColors.primaryLinearGradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: const Icon(
          Icons.account_balance_wallet_outlined,
          color: Colors.white,
          size: 28,
        ),
      ),
      const SizedBox(width: 16),
      const Expanded(
        child: PanelTitle(
          title: '月間予算',
          subtitle: '毎月の支出上限を設定',
          color: AppColors.primary,
        ),
      ),
    ],
  );

  Widget _buildEditActions() {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: onCancel,
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: Colors.grey.shade400),
              shape: shape,
            ),
            child: const Text('キャンセル'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: onSave,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: shape,
            ),
            child: const Text('保存'),
          ),
        ),
      ],
    );
  }

  Widget _buildEditButton() => ElevatedButton.icon(
    onPressed: onEdit,
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    icon: const Icon(Icons.edit_outlined),
    label: const Text('予算を変更', style: TextStyle(fontWeight: FontWeight.w600)),
  );
}

class _CurrentBudget extends StatelessWidget {
  const _CurrentBudget(this.amount);

  final double amount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          Text(
            '現在の月間予算',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            formatYen(amount),
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _BudgetInput extends StatelessWidget {
  const _BudgetInput({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    keyboardType: TextInputType.number,
    inputFormatters: [
      FilteringTextInputFormatter.digitsOnly,
      CurrencyInputFormatter(),
    ],
    decoration: InputDecoration(
      labelText: '月間予算',
      hintText: '例: 100,000',
      prefixText: '¥',
      suffixText: '円',
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      filled: true,
      fillColor: Colors.white,
    ),
    style: Theme.of(context).textTheme.titleLarge?.copyWith(
      fontWeight: FontWeight.bold,
      color: AppColors.primary,
    ),
    textAlign: TextAlign.center,
  );
}
