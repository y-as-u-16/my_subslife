import 'dart:math';

import 'package:flutter/material.dart';
import 'package:subslife/core/format/amount_format.dart';
import 'package:subslife/core/l10n/l10n.dart';
import 'package:subslife/core/money/money.dart';
import 'package:subslife/core/theme/app_layout.dart';

/// 通貨の印を付けた金額。数字の後ろに付くもの（「円」や単位）は小さく添える。
class MoneyText extends StatelessWidget {
  const MoneyText(this.money, {this.style, this.unit, super.key});

  static const _suffixScale = 0.62;
  static const _minSuffixSize = 11.0;
  static const _defaultSize = 17.0;

  final Money money;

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
    final number = formatAmount(money.amount, money.currency);
    final label = context.l10n.moneyLabel(money);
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

/// 一覧の行の右に置く金額。換算した額があれば、下に小さく添える。
class RowMoney extends StatelessWidget {
  const RowMoney(this.money, {this.converted, this.unit, super.key});

  final Money money;
  final Money? converted;
  final String? unit;

  @override
  Widget build(BuildContext context) {
    final converted = this.converted;
    final amount = MoneyText(money, unit: unit);
    if (converted == null) return amount;
    return Column(
      mainAxisSize: MainAxisSize.min,
      // 文字サイズが大きいときは、金額が名前の下へ回って左にそろう。
      crossAxisAlignment: context.isLargeText
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.end,
      children: [
        amount,
        Text(
          context.l10n.moneyLabel(converted),
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
