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
    TextSelection? selection,
  }) => AmountInputFormatter(currency, groupsDigits: groupsDigits)
      .formatEditUpdate(
        TextEditingValue(
          text: before,
          selection:
              selection ?? TextSelection.collapsed(offset: before.length),
        ),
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

  test('全部を選んで貼り付けた桁区切りを、打った小数点と間違えない', () {
    const all = TextSelection(baseOffset: 0, extentOffset: 4);

    expect(format('1,299', before: '1299', selection: all).text, '1299');
    expect(format('1,500', before: '1000', selection: all).text, '1500');
    expect(
      format(
        '1,500',
        before: '1000',
        selection: all,
        currency: Currency.jpy,
      ).text,
      '1500',
    );
  });

  test('数字で始まらない入力は受け付けない', () {
    for (final input in ['-5', 'abc']) {
      expect(format(input).text, '', reason: input);
    }
  });

  test('先頭が小数点でも、打った数字を残す', () {
    expect(format('.', before: '').text, '.');
    expect(format('.99', before: '.9').text, '.99');
    expect(format('.99', before: '9.99').text, '.99');
  });

  test('小数点を足せない場所で打っても、後ろの桁を消さない', () {
    const yen = Currency.jpy;
    expect(format('100.000', before: '100000', currency: yen).text, '100000');
    expect(
      format('1,,000', before: '1,000', currency: yen, groupsDigits: true).text,
      '1,000',
    );
    expect(format('1.234.50', before: '1234.50').text, '1234.50');
    expect(format('10.000', before: '10000').text, '10000');
    expect(format('10.00', before: '1000').text, '10.00');
    expect(format('1,,500', before: '1,500', groupsDigits: true).text, '1,500');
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
