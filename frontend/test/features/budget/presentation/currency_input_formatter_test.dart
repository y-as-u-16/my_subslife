import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/features/budget/presentation/currency_input_formatter.dart';

void main() {
  TextEditingValue format(String input) => CurrencyInputFormatter()
      .formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: input));

  test('3 桁ごとに区切り直し、カーソルを末尾に置く', () {
    final value = format('12,3456');

    expect(value.text, '123,456');
    expect(value.selection, const TextSelection.collapsed(offset: 7));
  });

  test('空の入力はそのまま、読めない入力は 0 にする', () {
    expect(format('').text, '');
    expect(format('99999999999999999999').text, '0');
  });
}
