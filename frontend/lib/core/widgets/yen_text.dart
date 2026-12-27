import 'dart:math';

import 'package:flutter/material.dart';
import 'package:subslife/core/format/amount_format.dart';
import 'package:subslife/core/l10n/l10n.dart';

/// 円の印を付けた金額。数字の後ろに付くもの（「円」や単位）は小さく添える。
class YenText extends StatelessWidget {
  const YenText(this.amount, {this.style, this.unit, super.key});

  static const _suffixScale = 0.62;
  static const _minSuffixSize = 11.0;
  static const _defaultSize = 17.0;

  final double amount;

  /// 省くと、一覧の金額の大きさになる。
  final TextStyle? style;

  /// 金額のあとに添える単位。「/ 月」など。
  final String? unit;

  @override
  Widget build(BuildContext context) {
    final style = this.style ?? Theme.of(context).textTheme.titleMedium;
    final suffixSize = max(
      (style?.fontSize ?? _defaultSize) * _suffixScale,
      _minSuffixSize,
    );
    final number = formatAmount(amount);
    final label = context.l10n.yenLabel(amount);
    final numberEnd = label.indexOf(number) + number.length;
    final unit = this.unit;
    return Text.rich(
      TextSpan(
        text: label.substring(0, numberEnd),
        children: [
          TextSpan(
            text: [
              label.substring(numberEnd),
              if (unit != null) unit,
            ].join(' '),
            style: TextStyle(
              fontSize: suffixSize,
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
