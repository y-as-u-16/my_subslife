import 'package:flutter/services.dart';
import 'package:subslife/core/format/amount_format.dart';

/// 入力した数字を、3 桁ごとに区切り直す。
class CurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) return newValue;

    final value = int.tryParse(newValue.text.replaceAll(',', '')) ?? 0;
    final text = formatInteger(value);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
