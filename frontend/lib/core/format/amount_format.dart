import 'package:intl/intl.dart';

final _format = NumberFormat('#,###');

/// 円未満を四捨五入し、3 桁ごとに区切る。
String formatAmount(double amount) => _format.format(amount.round());

String formatYen(double amount) => '¥${formatAmount(amount)}';

/// double にすると桁が落ちる大きな整数も、そのまま区切る。
String formatInteger(int amount) => _format.format(amount);
