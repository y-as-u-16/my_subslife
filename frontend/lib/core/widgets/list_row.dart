import 'package:flutter/material.dart';
import 'package:subslife/core/l10n/l10n.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/theme/app_layout.dart';

/// 一覧の 1 行。左に丸、真ん中に名前と補足、右に金額などを置く。
///
/// 文字サイズが大きいときは、右のものを名前の下へ回す。
class ListRow extends StatelessWidget {
  const ListRow({
    required this.title,
    this.leading,
    this.subtitle,
    this.trailing,
    this.onTap,
    super.key,
  });

  final Widget? leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final leading = this.leading;
    final trailing = this.trailing;
    final isStacked = context.isLargeText;
    return MergeSemantics(
      child: Semantics(
        button: onTap != null,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                if (leading != null) ...[leading, const SizedBox(width: 13)],
                Expanded(child: _buildTexts(context, isStacked: isStacked)),
                if (trailing != null && !isStacked) ...[
                  const SizedBox(width: 12),
                  trailing,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTexts(BuildContext context, {required bool isStacked}) {
    final text = Theme.of(context).textTheme;
    final subtitle = this.subtitle;
    final trailing = this.trailing;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: text.titleSmall,
        ),
        if (subtitle != null)
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Text(subtitle, style: text.bodySmall),
          ),
        if (trailing != null && isStacked)
          Padding(padding: const EdgeInsets.only(top: 4), child: trailing),
      ],
    );
  }
}

/// 行の左に置く丸。
class RowCircle extends StatelessWidget {
  const RowCircle.icon(IconData this.icon, {super.key}) : day = null;

  /// サブスクの引き落とし日。コインの色にする。
  const RowCircle.billingDay(int this.day, {super.key}) : icon = null;

  static const _size = 42.0;

  final IconData? icon;
  final int? day;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final day = this.day;
    return Container(
      width: _size,
      height: _size,
      padding: const EdgeInsets.all(8),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: day == null ? colors.tint : colors.coin,
        shape: BoxShape.circle,
      ),
      child: day == null
          ? Icon(icon, size: 22, color: colors.key)
          : FittedBox(
              child: Text(
                '$day',
                semanticsLabel: context.l10n.commonBillingDay(day),
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(color: colors.onCoin),
              ),
            ),
    );
  }
}
