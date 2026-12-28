import 'package:subslife/core/money/currency.dart';

/// 通貨の付いた金額。
class Money {
  const Money(this.amount, this.currency, {this.isApproximate = false});

  final double amount;
  final Currency currency;

  /// 参考のレートで換算した金額を含み、実際の請求額とは少し違う。
  final bool isApproximate;

  Money withAmount(double amount) =>
      Money(amount, currency, isApproximate: isApproximate);

  @override
  bool operator ==(Object other) =>
      other is Money &&
      other.amount == amount &&
      other.currency == currency &&
      other.isApproximate == isApproximate;

  @override
  int get hashCode => Object.hash(amount, currency, isApproximate);

  @override
  String toString() =>
      'Money(${isApproximate ? '~' : ''}$amount ${currency.code})';
}
