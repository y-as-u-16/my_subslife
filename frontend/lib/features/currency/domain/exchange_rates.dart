import 'package:subslife/core/money/currency.dart';

/// ある日の為替レート。
class ExchangeRates {
  ExchangeRates({required Map<Currency, double> perDollar, required this.date})
    : perDollar = Map.unmodifiable(perDollar);

  /// レートの基準になる通貨。
  static const base = Currency.usd;

  /// 1 ドルが、それぞれの通貨でいくらになるか。ドル自身は含まない。
  final Map<Currency, double> perDollar;

  /// レートが決まった日。土日や祝日は、取った日より前になる。
  final DateTime date;

  /// [from] の 1 が [to] でいくらになるか。分からなければ null。
  double? rateOf({required Currency from, required Currency to}) {
    if (from == to) return 1;
    final fromRate = _perDollarOf(from);
    final toRate = _perDollarOf(to);
    return fromRate == null || toRate == null ? null : toRate / fromRate;
  }

  double? _perDollarOf(Currency currency) =>
      currency == base ? 1 : perDollar[currency];
}
