import 'package:intl/intl.dart';
import 'package:subslife/core/l10n/l10n.dart';
import 'package:subslife/core/money/currency.dart';
import 'package:subslife/core/money/money.dart';

final _integer = NumberFormat('#,###');
final _rate = NumberFormat('#,##0.##');
final _decimals = {
  for (final currency in Currency.values)
    currency: currency.decimalDigits == 0
        ? _integer
        : NumberFormat('#,##0.${'0' * currency.decimalDigits}'),
};

/// 通貨の小数の桁数に四捨五入し、3 桁ごとに区切る。
String formatAmount(double amount, Currency currency) =>
    (_decimals[currency] ?? _integer).format(
      currency.decimalDigits == 0 ? amount.round() : amount,
    );

/// double にすると桁が落ちる大きな整数も、そのまま区切る。
String formatInteger(int amount) => _integer.format(amount);

/// 入力欄に入れる形。小数が無ければ「.0」を付けない。
String? formatAmountInput(double? amount) {
  if (amount == null) return null;
  return _isWhole(amount) ? '${amount.toInt()}' : '$amount';
}

/// 3 桁ごとに区切る入力欄に入れる形。
String formatGroupedAmountInput(double amount, Currency currency) =>
    _isWhole(amount)
    ? formatInteger(amount.toInt())
    : formatAmount(amount, currency);

bool _isWhole(double amount) => amount == amount.truncateToDouble();

extension MoneyLabel on AppLocalizations {
  /// 通貨の印まで付けた金額。印の形と位置は、通貨と言語で変わる。
  String moneyLabel(Money money) {
    final label = _withSymbol(
      formatAmount(money.amount, money.currency),
      money.currency,
    );
    return money.isApproximate ? amountApproximate(label) : label;
  }

  /// 上限のような、小数の無い金額。
  String wholeAmountLabel(int amount, Currency currency) =>
      _withSymbol(formatInteger(amount), currency);

  /// 為替レート。円でも小数まで出す。
  String rateLabel(double rate, Currency currency) =>
      _withSymbol(_rate.format(rate), currency);

  /// グラフの目盛りに使う、短い金額。日本語は「5万」、英語は「50K」になる。
  String compactAmountLabel(double amount, Currency currency) =>
      NumberFormat.compact(
        locale: localeName,
      ).format(currency.decimalDigits == 0 ? amount.round() : amount);

  String _withSymbol(String amount, Currency currency) => switch (currency) {
    Currency.jpy => amountYen(amount),
    Currency.usd => amountUsd(amount),
  };
}
