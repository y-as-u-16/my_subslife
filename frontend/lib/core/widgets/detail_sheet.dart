import 'package:flutter/material.dart';
import 'package:subslife/core/format/amount_format.dart';
import 'package:subslife/core/l10n/l10n.dart';
import 'package:subslife/core/money/money.dart';
import 'package:subslife/core/theme/app_layout.dart';
import 'package:subslife/core/widgets/list_row.dart';
import 'package:subslife/core/widgets/money_text.dart';

/// 1 件の詳細を画面の下から出すシート。
class DetailSheet extends StatelessWidget {
  const DetailSheet({
    required this.icon,
    required this.title,
    required this.amount,
    required this.details,
    required this.footer,
    this.converted,
    super.key,
  });

  final IconData icon;
  final String title;
  final Money amount;

  /// 合計の通貨に換算した額。あれば [amount] の下に添える。
  final Money? converted;

  /// 項目名と値。上から順に並べる。
  final List<(String label, String value)> details;

  final Widget footer;

  static Future<void> show(
    BuildContext context, {
    required WidgetBuilder builder,
  }) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: builder,
  );

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final converted = this.converted;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          context.gutter + 4,
          0,
          context.gutter + 4,
          16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                RowCircle.icon(icon),
                const SizedBox(width: 13),
                Expanded(child: Text(title, style: text.titleLarge)),
              ],
            ),
            const SizedBox(height: 12),
            MoneyText(amount, style: text.displaySmall),
            if (converted != null)
              Text(context.l10n.moneyLabel(converted), style: text.bodyMedium),
            const SizedBox(height: 12),
            for (final (label, value) in details) ...[
              const Divider(),
              _DetailRow(label: label, value: value),
            ],
            const SizedBox(height: 16),
            footer,
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Text(label, style: text.bodySmall),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: text.titleSmall,
            ),
          ),
        ],
      ),
    );
  }
}
