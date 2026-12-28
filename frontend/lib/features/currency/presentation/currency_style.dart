import 'package:flutter/material.dart';
import 'package:subslife/core/l10n/l10n.dart';
import 'package:subslife/core/money/currency.dart';

extension CurrencyStyle on Currency {
  IconData get icon => switch (this) {
    Currency.jpy => Icons.currency_yen_rounded,
    Currency.usd => Icons.attach_money_rounded,
  };

  String label(AppLocalizations l10n) => switch (this) {
    Currency.jpy => l10n.currencyYen,
    Currency.usd => l10n.currencyUsd,
  };

  /// 入力欄の右端に出す単位。
  String unit(AppLocalizations l10n) => switch (this) {
    Currency.jpy => l10n.amountYenUnit,
    Currency.usd => l10n.amountUsdUnit,
  };

  TextInputType get keyboardType =>
      TextInputType.numberWithOptions(decimal: decimalDigits > 0);

  /// 入力欄に薄く出す例。
  String get inputHint => switch (this) {
    Currency.jpy => '1000',
    Currency.usd => '9.99',
  };
}
