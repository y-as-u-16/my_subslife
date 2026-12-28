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
    final input = _withDecimalPoint(oldValue, newValue.text);
    if (input == null) return oldValue;
    final text = _clean(input);
    if (text == newValue.text) return newValue;
    if (text == oldValue.text) return oldValue;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  /// 小数点が「,」の地域では、キーボードに「.」が無い。打った「,」だけを小数点と読む。
  ///
  /// 小数点を足せない場所で打ったときは null。そのまま整形すると、後ろの桁が消える。
  String? _withDecimalPoint(TextEditingValue before, String after) {
    final index = _typedIndex(before, after);
    if (index == null || !const [',', '.'].contains(after[index])) return after;
    final digitsBehind = after
        .substring(index + 1)
        .replaceAll(_decorations, '')
        .length;
    if (currency.decimalDigits == 0 ||
        before.text.contains('.') ||
        digitsBehind > currency.decimalDigits) {
      return null;
    }
    return after.replaceRange(index, index + 1, '.');
  }

  /// 1 文字だけ打ち足した場所。選んだ範囲の置き換えは、貼り付けでありうるので null。
  int? _typedIndex(TextEditingValue before, String after) {
    final text = before.text;
    if (!before.selection.isCollapsed || after.length != text.length + 1) {
      return null;
    }
    var index = 0;
    while (index < text.length && text[index] == after[index]) {
      index++;
    }
    return after.substring(index + 1) == text.substring(index) ? index : null;
  }

  String _clean(String input) {
    final digits = currency.decimalDigits;
    final pattern = digits == 0 ? r'^\d*' : '^\\d*(\\.\\d{0,$digits})?';
    final text =
        RegExp(pattern).stringMatch(input.replaceAll(_decorations, '')) ?? '';
    if (!groupsDigits || text.isEmpty) return text;

    final [whole, ...decimals] = text.split('.');
    final grouped = formatInteger(int.tryParse(whole) ?? 0);
    return [grouped, ...decimals].join('.');
  }
}
