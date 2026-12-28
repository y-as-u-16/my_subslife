import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/core/money/currency.dart';
import 'package:subslife/features/currency/data/exchange_rates_mapper.dart';

import '../../../support/fake_rates.dart';

void main() {
  Map<String, Object?> row({
    Object? base = 'USD',
    Object? quote = 'JPY',
    Object? rate = 161.99,
    Object? date = '2026-12-28',
  }) => {'date': date, 'base': base, 'quote': quote, 'rate': rate};

  test('応答から、1 ドルの円とレートの日付を読む', () {
    final rates = exchangeRatesFromResponse([row()]);

    expect(rates.perDollar, {Currency.jpy: 161.99});
    expect(rates.date, DateTime(2026, 12, 28));
  });

  test('おかしな応答は受け付けない', () {
    final broken = <String, Object?>{
      '一覧ではない': {'rate': 161.99},
      '空': <Object?>[],
      'null': null,
      '0': [row(rate: 0)],
      '負': [row(rate: -1)],
      '桁外れに大きい': [row(rate: 1e308)],
      '逆向き': [row(rate: 0.0062)],
      '無限': [row(rate: double.infinity)],
      '文字のレート': [row(rate: '161.99')],
      'レートの欠け': [row(rate: null)],
      '別の通貨': [row(quote: 'EUR')],
      '別の基準': [row(base: 'EUR')],
      '日付の欠け': [row(date: null)],
      '読めない日付': [row(date: 'today')],
    };
    for (final MapEntry(:key, :value) in broken.entries) {
      expect(
        () => exchangeRatesFromResponse(value),
        throwsFormatException,
        reason: key,
      );
    }
  });

  test('保存した形から、同じ値に戻る', () {
    final fetchedAt = DateTime(2025, 6, 18, 10);
    final stored = storedRatesFromJson(
      jsonDecode(
        jsonEncode(
          storedRatesToJson((rates: yenRate(161.99), fetchedAt: fetchedAt)),
        ),
      ),
    );

    expect(stored.rates.perDollar, {Currency.jpy: 161.99});
    expect(stored.rates.date, DateTime(2025, 6, 17));
    expect(stored.fetchedAt, fetchedAt);
  });

  test('保存した形が違えば受け付けない', () {
    for (final json in [null, <String, Object?>{}, 'x']) {
      expect(() => storedRatesFromJson(json), throwsFormatException);
    }
  });
}
