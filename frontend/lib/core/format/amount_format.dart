import 'package:intl/intl.dart';

final _format = NumberFormat('#,###');

/// 円未満を四捨五入し、3 桁ごとに区切る。
String formatAmount(double amount) => _format.format(amount.round());

String formatYen(double amount) => '${formatAmount(amount)}円';

/// double にすると桁が落ちる大きな整数も、そのまま区切る。
String formatInteger(int amount) => _format.format(amount);

/// 入力欄に入れる形。円未満が無ければ「.0」を付けない。
String? formatAmountInput(double? amount) {
  if (amount == null) return null;
  final isWhole = amount == amount.truncateToDouble();
  return isWhole ? '${amount.toInt()}' : '$amount';
}
