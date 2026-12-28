import 'package:flutter/material.dart';
import 'package:subslife/core/format/amount_input_formatter.dart';
import 'package:subslife/core/l10n/l10n.dart';
import 'package:subslife/core/money/currency.dart';
import 'package:subslife/core/money/money.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/hero_scaffold.dart';
import 'package:subslife/core/widgets/money_text.dart';
import 'package:subslife/features/currency/presentation/currency_style.dart';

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

  final Money monthlyBudget;
  final bool isEditing;
  final TextEditingController inputController;
  final VoidCallback onEdit;
  final VoidCallback onCancel;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final currency = monthlyBudget.currency;
    final primaryStyle = FilledButton.styleFrom(
      backgroundColor: colors.coin,
      foregroundColor: colors.onCoin,
    );
    if (!isEditing) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HeroFigure(
            label: l10n.budgetMonthly,
            value: MoneyText(monthlyBudget, style: context.heroValueStyle),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: onEdit,
            style: primaryStyle,
            child: Text(l10n.budgetChange),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.budgetMonthly, style: context.heroLabelStyle),
        const SizedBox(height: 8),
        TextFormField(
          controller: inputController,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [AmountInputFormatter(currency, groupsDigits: true)],
          style: Theme.of(context).textTheme.titleLarge,
          decoration: InputDecoration(
            hintText: switch (currency) {
              Currency.jpy => l10n.budgetInputHintYen,
              Currency.usd => l10n.budgetInputHintUsd,
            },
            suffixText: currency.unit(l10n),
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
                child: Text(l10n.commonCancel),
              ),
            ),
            Expanded(
              child: FilledButton(
                onPressed: onSave,
                style: primaryStyle,
                child: Text(l10n.commonSave),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
