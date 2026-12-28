import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:subslife/core/format/amount_format.dart';
import 'package:subslife/core/l10n/l10n.dart';
import 'package:subslife/core/money/currency.dart';
import 'package:subslife/core/money/money.dart';
import 'package:subslife/core/widgets/choice_row.dart';
import 'package:subslife/core/widgets/result_snack_bar.dart';
import 'package:subslife/core/widgets/section_card.dart';
import 'package:subslife/features/currency/presentation/currency_style.dart';
import 'package:subslife/features/currency/presentation/currency_view_model.dart';
import 'package:subslife/features/currency/presentation/widgets/rate_note.dart';

/// 合計の通貨を選ぶ一覧。
class CurrencySection extends StatelessWidget {
  const CurrencySection({super.key});

  /// 確認の文で、通貨だけが変わることを示す例の金額。
  static const _exampleAmount = 1000.0;

  Future<void> _select(BuildContext context, Currency currency) async {
    final viewModel = context.read<CurrencyViewModel>();
    if (currency == viewModel.totalCurrency) return;
    final isConfirmed = await _confirmChange(
      context,
      from: viewModel.totalCurrency,
      to: currency,
    );
    if (!isConfirmed) return;
    try {
      await viewModel.select(currency);
    } on Object {
      if (!context.mounted) return;
      showResult(context, context.l10n.currencySaveFailed, isSuccess: false);
    }
  }

  /// 支出と予算は換算されず、数字の意味だけが変わるので、先に知らせる。
  Future<bool> _confirmChange(
    BuildContext context, {
    required Currency from,
    required Currency to,
  }) async {
    final l10n = context.l10n;
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.currencyChangeTitle(to.label(l10n))),
        content: SingleChildScrollView(
          child: Text(
            l10n.currencyChangeNote(
              l10n.moneyLabel(Money(_exampleAmount, from)),
              l10n.moneyLabel(Money(_exampleAmount, to)),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.currencyChange),
          ),
        ],
      ),
    );
    return isConfirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.watch<CurrencyViewModel>();
    final rates = viewModel.rates;
    final rate = rates == null ? null : l10n.exchangeRateLabel(rates);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(l10n.currencyTotalTitle),
        SectionCard(
          children: [
            for (final currency in Currency.values)
              ChoiceRow(
                icon: currency.icon,
                title: currency.label(l10n),
                isSelected: currency == viewModel.totalCurrency,
                onTap: () => _select(context, currency),
              ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
          child: Text(
            [
              l10n.currencyTotalNote,
              if (rate != null) l10n.currencyRateSource(rate),
            ].join('\n'),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}
