/// サブスクの料金と、合計に選べる通貨。
enum Currency {
  jpy('JPY', decimalDigits: 0),
  usd('USD', decimalDigits: 2);

  const Currency(this.code, {required this.decimalDigits});

  /// 知らない値は、通貨を選べなかった版と同じ円として読む。
  factory Currency.fromCode(String? code) =>
      values.firstWhere((item) => item.code == code, orElse: () => jpy);

  /// 保存とレートの取得に使う値（ISO 4217）。既存のデータを読むため変えられない。
  final String code;

  /// 小数点以下の桁数。
  final int decimalDigits;

  /// 入力した金額 [input] の小数の桁数が、この通貨に収まるか。
  bool allowsDecimalsOf(String input) {
    final point = input.indexOf('.');
    return point < 0 || input.trim().length - point - 1 <= decimalDigits;
  }
}
