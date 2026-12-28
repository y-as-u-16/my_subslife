import 'package:flutter/material.dart';
import 'package:subslife/core/money/money.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/theme/app_layout.dart';
import 'package:subslife/core/widgets/hero_scaffold.dart';
import 'package:subslife/core/widgets/money_text.dart';

/// 緑の面に並べる、内訳の枠。文字サイズが大きいときは縦に積む。
class HeroTiles extends StatelessWidget {
  const HeroTiles(this.items, {super.key});

  static const _gap = 10.0;

  final List<({String label, Money amount})> items;

  @override
  Widget build(BuildContext context) {
    final tiles = [
      for (final item in items)
        _HeroTile(label: item.label, amount: item.amount),
    ];
    if (context.isLargeText) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _gap,
        children: tiles,
      );
    }
    return Row(
      spacing: _gap,
      children: [for (final tile in tiles) Expanded(child: tile)],
    );
  }
}

class _HeroTile extends StatelessWidget {
  const _HeroTile({required this.label, required this.amount});

  final String label;
  final Money amount;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: colors.heroTile,
        borderRadius: BorderRadius.circular(16),
      ),
      child: HeroFigure(
        label: label,
        value: MoneyText(
          amount,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(color: colors.onHero),
        ),
      ),
    );
  }
}
