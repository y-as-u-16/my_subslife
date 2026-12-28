import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/core/format/amount_format.dart';
import 'package:subslife/core/l10n/l10n.dart';
import 'package:subslife/core/money/currency.dart';
import 'package:subslife/core/money/money.dart';

import '../../support/localized_app.dart';

void main() {
  test('円未満を四捨五入して 3 桁ごとに区切る', () {
    expect(formatAmount(1234567.5, Currency.jpy), '1,234,568');
  });

  test('ドルは、セントまで必ず 2 桁で出す', () {
    expect(formatAmount(9.99, Currency.usd), '9.99');
    expect(formatAmount(1234.5, Currency.usd), '1,234.50');
    expect(formatAmount(20, Currency.usd), '20.00');
  });

  test('円の書き方は言語ごとに変わり、ドルは変わらない', () {
    final ja = lookupAppLocalizations(japanese);
    final en = lookupAppLocalizations(english);

    expect(ja.moneyLabel(const Money(1234.4, Currency.jpy)), '1,234円');
    expect(ja.moneyLabel(const Money(0, Currency.jpy)), '0円');
    expect(en.moneyLabel(const Money(1234.4, Currency.jpy)), '¥1,234');
    for (final l10n in [ja, en]) {
      expect(l10n.moneyLabel(const Money(9.99, Currency.usd)), r'$9.99');
    }
  });

  test('換算した金額には、おおよその印を付ける', () {
    const money = Money(3240, Currency.jpy, isApproximate: true);

    expect(lookupAppLocalizations(japanese).moneyLabel(money), '約 3,240円');
    expect(lookupAppLocalizations(english).moneyLabel(money), '≈ ¥3,240');
  });

  test('円のレートは、小数まで出す', () {
    final ja = lookupAppLocalizations(japanese);

    expect(ja.rateLabel(161.99, Currency.jpy), '161.99円');
  });

  test('グラフの目盛りの金額は、言語ごとの短い形になる', () {
    final ja = lookupAppLocalizations(japanese);
    final en = lookupAppLocalizations(english);

    expect(ja.compactAmountLabel(50000, Currency.jpy), '5万');
    expect(en.compactAmountLabel(50000, Currency.jpy), '50K');
  });

  test('double では表せない大きな整数も、桁を落とさない', () {
    expect(formatInteger(9007199254740993), '9,007,199,254,740,993');
  });

  test('入力欄には、円未満があるときだけ小数を付ける', () {
    expect(formatAmountInput(1490), '1490');
    expect(formatAmountInput(1500.5), '1500.5');
    expect(formatAmountInput(null), isNull);
  });
}
