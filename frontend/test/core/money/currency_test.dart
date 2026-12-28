import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/core/money/currency.dart';

void main() {
  test('保存した値から読み、知らない値は円にする', () {
    expect(Currency.fromCode('USD'), Currency.usd);
    expect(Currency.fromCode('JPY'), Currency.jpy);
    expect(Currency.fromCode('XXX'), Currency.jpy);
    expect(Currency.fromCode(null), Currency.jpy);
  });

  test('小数の桁数が、通貨に収まるかを調べる', () {
    expect(Currency.usd.allowsDecimalsOf('9.99'), isTrue);
    expect(Currency.usd.allowsDecimalsOf('9.999'), isFalse);
    expect(Currency.jpy.allowsDecimalsOf('9'), isTrue);
    expect(Currency.jpy.allowsDecimalsOf('9.9'), isFalse);
  });
}
