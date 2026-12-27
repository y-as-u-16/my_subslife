import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/core/format/amount_format.dart';
import 'package:subslife/core/l10n/l10n.dart';

import '../../support/localized_app.dart';

void main() {
  test('円未満を四捨五入して 3 桁ごとに区切る', () {
    expect(formatAmount(1234567.5), '1,234,568');
  });

  test('円の書き方は、言語ごとに変わる', () {
    final ja = lookupAppLocalizations(japanese);
    final en = lookupAppLocalizations(english);

    expect(ja.yenLabel(1234.4), '1,234円');
    expect(ja.yenLabel(0), '0円');
    expect(en.yenLabel(1234.4), '¥1,234');
    expect(en.yenLabel(0), '¥0');
  });

  test('グラフの目盛りの金額は、言語ごとの短い形になる', () {
    final ja = lookupAppLocalizations(japanese);
    final en = lookupAppLocalizations(english);

    expect(ja.compactAmountLabel(50000), '5万');
    expect(en.compactAmountLabel(50000), '50K');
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
