import 'package:flutter/material.dart';
import 'package:subslife/core/money/money.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/theme/app_layout.dart';
import 'package:subslife/core/widgets/money_text.dart';

/// カテゴリ 1 つ分の金額と、全体に占める割合の棒。
///
/// 文字サイズが大きいときは、金額を名前の下へ回す。棒は左端をそろえ、色は 1 色だけにする。長さで比べるためのもので、色に意味は無い。
class ShareRow extends StatelessWidget {
  const ShareRow({
    required this.icon,
    required this.label,
    required this.amount,
    required this.ratio,
    super.key,
  });

  static const _barHeight = 8.0;

  final IconData icon;
  final String label;
  final Money amount;

  /// 全体に占める割合（0〜1）。
  final double ratio;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = Theme.of(context).textTheme;
    final figures = Wrap(
      spacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('${(ratio * 100).toStringAsFixed(0)}%', style: text.bodySmall),
        MoneyText(amount),
      ],
    );
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: colors.key),
                const SizedBox(width: 10),
                Expanded(child: Text(label, style: text.titleSmall)),
                if (!context.isLargeText) figures,
              ],
            ),
            if (context.isLargeText) figures,
            const SizedBox(height: 8),
            Container(
              height: _barHeight,
              alignment: Alignment.centerLeft,
              decoration: BoxDecoration(
                color: colors.tint,
                borderRadius: BorderRadius.circular(_barHeight / 2),
              ),
              child: FractionallySizedBox(
                widthFactor: ratio.clamp(0.0, 1.0),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.key,
                    borderRadius: BorderRadius.circular(_barHeight / 2),
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
