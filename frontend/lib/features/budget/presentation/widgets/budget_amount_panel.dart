import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/hero_scaffold.dart';
import 'package:subslife/core/widgets/yen_text.dart';
import 'package:subslife/features/budget/presentation/currency_input_formatter.dart';

/// 緑の面に置く、毎月の予算。編集を始めると入力欄に変わる。
class BudgetAmountPanel extends StatelessWidget {
  const BudgetAmountPanel({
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
  Widget build(BuildContext context) {
    final colors = context.colors;
    final primaryStyle = FilledButton.styleFrom(
      backgroundColor: colors.coin,
      foregroundColor: colors.onCoin,
    );
    if (!isEditing) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HeroFigure(
            label: '毎月の予算',
            value: YenText(monthlyBudget, style: context.heroValueStyle),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: onEdit,
            style: primaryStyle,
            child: const Text('予算を変更'),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('毎月の予算', style: context.heroLabelStyle),
        const SizedBox(height: 8),
        TextFormField(
          controller: inputController,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            CurrencyInputFormatter(),
          ],
          style: Theme.of(context).textTheme.titleLarge,
          decoration: const InputDecoration(
            hintText: '例: 100,000',
            suffixText: '円',
          ),
        ),
        const SizedBox(height: 16),
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: onCancel,
                style: OutlinedButton.styleFrom(
                  foregroundColor: colors.onHero,
                  side: BorderSide(color: colors.onHeroMuted),
                ),
                child: const Text('キャンセル'),
              ),
            ),
            Expanded(
              child: FilledButton(
                onPressed: onSave,
                style: primaryStyle,
                child: const Text('保存'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
