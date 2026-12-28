import 'dart:math';

import 'package:flutter/services.dart';
import 'package:subslife/core/format/amount_format.dart';
import 'package:subslife/core/money/currency.dart';

/// 金額の入力を、数字と、通貨に合う桁数の小数だけにする。
class AmountInputFormatter extends TextInputFormatter {
  AmountInputFormatter(this.currency, {this.groupsDigits = false});

  /// 貼り付けた金額に付いてくる、桁区切りや通貨の印。
  static final _decorations = RegExp(r'[^\d.\-]');

  final Currency currency;

  /// 3 桁ごとに区切るか。
  final bool groupsDigits;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = _clean(_withDecimalPoint(oldValue.text, newValue.text));
    if (text == newValue.text) return newValue;
    if (text == oldValue.text) return oldValue;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  /// 小数点が「,」の地域では、キーボードに「.」が無い。打った「,」だけを小数点と読む。
  String _withDecimalPoint(String before, String after) {
    if (after.length != before.length + 1) return after;
    var index = 0;
    while (index < min(before.length, after.length) &&
        before[index] == after[index]) {
      index++;
    }
    return after[index] == ','
        ? after.replaceRange(index, index + 1, '.')
        : after;
  }

  String _clean(String input) {
    final digits = currency.decimalDigits;
    final pattern = digits == 0 ? r'^\d+' : '^\\d+(\\.\\d{0,$digits})?';
    final text =
        RegExp(pattern).stringMatch(input.replaceAll(_decorations, '')) ?? '';
    if (!groupsDigits || text.isEmpty) return text;

    final [whole, ...decimals] = text.split('.');
    final grouped = formatInteger(int.tryParse(whole) ?? 0);
    return [grouped, ...decimals].join('.');
  }
}
