import 'dart:math';

import 'package:flutter/material.dart';
import 'package:subslife/core/format/amount_format.dart';

/// 数字を大きく、「円」を小さく添えた金額。
class YenText extends StatelessWidget {
  const YenText(this.amount, {this.style, this.unit, super.key});

  static const _yenScale = 0.62;
  static const _minYenSize = 11.0;
  static const _defaultSize = 17.0;

  final double amount;

  /// 省くと、一覧の金額の大きさになる。
  final TextStyle? style;

  /// 「円」のあとに添える単位。「/ 月」など。
  final String? unit;

  @override
  Widget build(BuildContext context) {
    final style = this.style ?? Theme.of(context).textTheme.titleMedium;
    final yenSize = max(
      (style?.fontSize ?? _defaultSize) * _yenScale,
      _minYenSize,
    );
    final unit = this.unit;
    return Text.rich(
      TextSpan(
        text: formatAmount(amount),
        children: [
          TextSpan(
            text: unit == null ? '円' : '円 $unit',
            style: TextStyle(
              fontSize: yenSize,
              fontWeight: FontWeight.w600,
              letterSpacing: 0,
            ),
          ),
        ],
      ),
      style: style?.copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}
