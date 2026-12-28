import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:subslife/core/format/amount_format.dart';
import 'package:subslife/core/format/date_format.dart';
import 'package:subslife/core/l10n/l10n.dart';
import 'package:subslife/core/money/currency.dart';
import 'package:subslife/core/widgets/hero_scaffold.dart';
import 'package:subslife/features/currency/domain/exchange_rates.dart';
import 'package:subslife/features/currency/domain/money_converter.dart';
import 'package:subslife/features/currency/presentation/currency_view_model.dart';

/// 緑の面の合計に添える説明。使ったレートか、合計に入っていない件数を出す。
///
/// 換算の無い合計では、何も出さない。
class RateNote extends StatelessWidget {
  const RateNote(this.total, {super.key});

  final MoneyTotal total;

  @override
  Widget build(BuildContext context) {
    final rates = context.watch<CurrencyViewModel>().rates;
    final text = total.missingCount > 0
        ? context.l10n.currencyMissing(total.missingCount)
        : total.money.isApproximate && rates != null
        ? context.l10n.exchangeRateLabel(rates)
        : null;
    if (text == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(text, style: context.heroLabelStyle),
    );
  }
}

extension ExchangeRateLabel on AppLocalizations {
  String? exchangeRateLabel(ExchangeRates rates) {
    final yen = rates.perDollar[Currency.jpy];
    if (yen == null) return null;
    return currencyRate(rateLabel(yen, Currency.jpy), dateLabel(rates.date));
  }
}
