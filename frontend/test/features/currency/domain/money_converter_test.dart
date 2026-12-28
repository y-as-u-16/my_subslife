import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/core/money/currency.dart';
import 'package:subslife/core/money/money.dart';
import 'package:subslife/features/currency/domain/money_converter.dart';

import '../../../support/fake_rates.dart';

void main() {
  const yen = Money(1000, Currency.jpy);
  const dollars = Money(20, Currency.usd);

  test('ドルを円に、円をドルに直し、換算した印を付ける', () {
    final rates = yenRate(160);

    expect(
      MoneyConverter(currency: Currency.jpy, rates: rates).convert(dollars),
      const Money(3200, Currency.jpy, isApproximate: true),
    );
    expect(
      MoneyConverter(currency: Currency.usd, rates: rates).convert(yen),
      const Money(6.25, Currency.usd, isApproximate: true),
    );
  });

  test('同じ通貨なら、レートが無くてもそのまま足し、換算額は添えない', () {
    const converter = MoneyConverter(currency: Currency.jpy);

    expect(converter.total([yen, yen]).money, const Money(2000, Currency.jpy));
    expect(converter.convertedOf(yen), isNull);
  });

  test('1 つでも換算が混ざれば、合計にも換算した印が付く', () {
    final total = MoneyConverter(
      currency: Currency.jpy,
      rates: yenRate(160),
    ).total([yen, dollars]);

    expect(total.money, const Money(4200, Currency.jpy, isApproximate: true));
    expect(total.missingCount, 0);
  });

  test('レートが無ければ、換算できない分は足さずに件数を数える', () {
    const converter = MoneyConverter(currency: Currency.jpy);
    final total = converter.total([yen, dollars, dollars]);

    expect(converter.convertedOf(dollars), isNull);
    expect(total.money, const Money(1000, Currency.jpy));
    expect(total.missingCount, 2);
  });
}
