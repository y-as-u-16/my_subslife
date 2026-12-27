import 'package:flutter/material.dart';
import 'package:subslife/core/l10n/l10n.dart';

/// 予算の何%で警告するかを決めるスライダー。
class BudgetWarningField extends StatelessWidget {
  const BudgetWarningField({
    required this.threshold,
    required this.onChanged,
    required this.onDecided,
    super.key,
  });

  static const _min = 0.5;

  /// 予算に対する割合（0〜1）。
  final double threshold;
  final ValueChanged<double> onChanged;

  /// スライダーから指を離したとき。
  final ValueChanged<double> onDecided;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final percent = (threshold * 100).round();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(context.l10n.budgetWarningTitle, style: text.titleSmall),
          Text(context.l10n.budgetWarningAt(percent), style: text.bodySmall),
          // 吹き出しを画面全体に重ねると、iOS ではスクロールしたあとに読み上げの要素が全部消える。
          Overlay.wrap(
            clipBehavior: Clip.none,
            child: Slider(
              value: threshold.clamp(_min, 1),
              min: _min,
              divisions: 10,
              label: '$percent%',
              semanticFormatterCallback: (value) => '${(value * 100).round()}%',
              onChanged: onChanged,
              onChangeEnd: onDecided,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('50%', style: text.bodySmall),
              Text('100%', style: text.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}
