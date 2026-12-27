import 'package:intl/intl.dart';
import 'package:subslife/core/l10n/l10n.dart';

final _format = NumberFormat('#,###');

/// 円未満を四捨五入し、3 桁ごとに区切る。
String formatAmount(double amount) => _format.format(amount.round());

/// double にすると桁が落ちる大きな整数も、そのまま区切る。
String formatInteger(int amount) => _format.format(amount);

/// 入力欄に入れる形。円未満が無ければ「.0」を付けない。
String? formatAmountInput(double? amount) {
  if (amount == null) return null;
  final isWhole = amount == amount.truncateToDouble();
  return isWhole ? '${amount.toInt()}' : '$amount';
}

extension YenLabel on AppLocalizations {
  /// 円の印まで付けた金額。印の形と位置は言語で変わる。
  String yenLabel(double amount) => amountYen(formatAmount(amount));

  /// グラフの目盛りに使う、短い金額。日本語は「5万」、英語は「50K」になる。
  String compactAmountLabel(double amount) =>
      NumberFormat.compact(locale: localeName).format(amount.round());
}
