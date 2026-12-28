import 'package:subslife/core/money/currency.dart';
import 'package:subslife/features/currency/domain/exchange_rates.dart';

/// 端末に保存した、最後に取れたレート。
typedef StoredRates = ({ExchangeRates rates, DateTime fetchedAt});

/// Frankfurter の応答を読む。
///
/// 形が違うときや、使えない値が 1 つでもあるときは [FormatException] を投げる。
ExchangeRates exchangeRatesFromResponse(Object? json) {
  if (json is! List<Object?>) throw const FormatException('レートの一覧ではない');
  final rows = json.whereType<Map<String, Object?>>().where(
    (row) => row['base'] == ExchangeRates.base.code,
  );
  return ExchangeRates(
    perDollar: _readRates((currency) => _rowOf(rows, currency)['rate']),
    date: _readDate(_rowOf(rows, _quotes.first)['date']),
  );
}

Map<String, Object?> storedRatesToJson(StoredRates stored) => {
  'date': stored.rates.date.toIso8601String(),
  'fetchedAt': stored.fetchedAt.toIso8601String(),
  'perDollar': {
    for (final MapEntry(:key, :value) in stored.rates.perDollar.entries)
      key.code: value,
  },
};

/// 使えない値が 1 つでもあるときは [FormatException] を投げる。
StoredRates storedRatesFromJson(Object? json) {
  if (json case {
    'date': final date,
    'fetchedAt': final fetchedAt,
    'perDollar': final Map<String, Object?> perDollar,
  }) {
    return (
      rates: ExchangeRates(
        perDollar: _readRates((currency) => perDollar[currency.code]),
        date: _readDate(date),
      ),
      fetchedAt: _readDate(fetchedAt),
    );
  }
  throw const FormatException('保存したレートの形が違う');
}

/// レートを取る通貨。
List<Currency> get exchangeQuotes => _quotes;

final _quotes = List<Currency>.unmodifiable(
  Currency.values.where((currency) => currency != ExchangeRates.base),
);

Map<String, Object?> _rowOf(
  Iterable<Map<String, Object?>> rows,
  Currency quote,
) => rows.firstWhere(
  (row) => row['quote'] == quote.code,
  orElse: () => throw FormatException('${quote.code} のレートが無い'),
);

Map<Currency, double> _readRates(Object? Function(Currency currency) valueOf) =>
    {
      for (final currency in _quotes)
        currency: _readRate(currency, valueOf(currency)),
    };

/// 桁や向きを間違えたレートで、合計を何百倍にもしないための範囲。
({double min, double max}) _plausibleRange(Currency currency) =>
    switch (currency) {
      Currency.jpy => (min: 10, max: 10000),
      ExchangeRates.base => (min: 1, max: 1),
    };

double _readRate(Currency currency, Object? value) {
  final (:min, :max) = _plausibleRange(currency);
  if (value is! num || !(value >= min && value <= max)) {
    throw FormatException('使えないレート: $value');
  }
  return value.toDouble();
}

DateTime _readDate(Object? value) {
  final date = value is String ? DateTime.tryParse(value) : null;
  return date ?? (throw FormatException('日付ではない: $value'));
}
