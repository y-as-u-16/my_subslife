import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/core/format/amount_input_formatter.dart';
import 'package:subslife/core/money/currency.dart';

void main() {
  TextEditingValue format(
    String input, {
    String before = '',
    Currency currency = Currency.usd,
    bool groupsDigits = false,
  }) => AmountInputFormatter(currency, groupsDigits: groupsDigits)
      .formatEditUpdate(
        TextEditingValue(text: before),
        TextEditingValue(text: input),
      );

  test('ドルは小数 2 桁まで、円は整数だけを受け付ける', () {
    expect(format('9.99').text, '9.99');
    expect(format('9.999', before: '9.99').text, '9.99');
    expect(format('9.', before: '9').text, '9.');
    expect(format('9.', before: '9', currency: Currency.jpy).text, '9');
    expect(format('1490', currency: Currency.jpy).text, '1490');
  });

  test('小数点の代わりに打った「,」は、小数点にする', () {
    expect(format('9,', before: '9').text, '9.');
    expect(format('9,', before: '9', currency: Currency.jpy).text, '9');
  });

  test('貼り付けた金額の、桁区切りと通貨の印は除く', () {
    expect(format(r'$1,234.50').text, '1234.50');
    expect(format('1,234円', currency: Currency.jpy).text, '1234');
    expect(format('￥1,234', currency: Currency.jpy).text, '1234');
  });

  test('数字で始まらない入力は受け付けない', () {
    for (final input in ['-5', 'abc', '.5', '..']) {
      expect(format(input).text, '', reason: input);
    }
  });

  test('3 桁ごとに区切り直し、カーソルを末尾に置く', () {
    final value = format('12,3456', before: '12,345', groupsDigits: true);

    expect(value.text, '123,456');
    expect(value.selection, const TextSelection.collapsed(offset: 7));
  });

  test('区切る入力欄でも、小数を打てる', () {
    expect(format('1234.5', groupsDigits: true).text, '1,234.5');
    expect(
      format('1,234.', before: '1,234', groupsDigits: true).text,
      '1,234.',
    );
  });

  test('空の入力はそのまま、読めない入力は 0 にする', () {
    expect(format('', groupsDigits: true).text, '');
    expect(format('99999999999999999999', groupsDigits: true).text, '0');
  });
}
