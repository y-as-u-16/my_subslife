import 'package:flutter/material.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/theme/app_theme.dart';

/// 中身を線で区切って縦に並べる、角の丸い面。
class SectionCard extends StatelessWidget {
  const SectionCard({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surface,
    borderRadius: AppTheme.cardRadius,
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, child) in children.indexed) ...[
          if (index > 0) const CardDivider(),
          child,
        ],
      ],
    ),
  );
}

/// [SectionCard] と同じ見た目で、件数の多い一覧を見える分だけ作る。
class SliverSectionCard extends StatelessWidget {
  const SliverSectionCard({
    required this.itemCount,
    required this.itemBuilder,
    super.key,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  @override
  Widget build(BuildContext context) => DecoratedSliver(
    decoration: BoxDecoration(
      color: context.colors.surface,
      borderRadius: AppTheme.cardRadius,
    ),
    sliver: SliverList.separated(
      itemCount: itemCount,
      separatorBuilder: (_, _) => const CardDivider(),
      itemBuilder: (context, index) => Material(
        type: MaterialType.transparency,
        borderRadius: _cornersOf(index),
        clipBehavior: Clip.antiAlias,
        child: itemBuilder(context, index),
      ),
    ),
  );

  // 押したときの波紋が、上下の丸い角からはみ出さないようにする。
  BorderRadius _cornersOf(int index) => BorderRadius.vertical(
    top: index == 0 ? AppTheme.cardRadius.topLeft : Radius.zero,
    bottom: index == itemCount - 1
        ? AppTheme.cardRadius.bottomLeft
        : Radius.zero,
  );
}

class CardDivider extends StatelessWidget {
  const CardDivider({super.key});

  @override
  Widget build(BuildContext context) =>
      const Divider(height: 1, indent: 16, endIndent: 16);
}

/// 面の上に付ける見出し。
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {this.note, super.key});

  final String title;

  /// 右端に添える件数など。
  final String? note;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final note = this.note;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 24, 4, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: text.titleMedium),
            ),
          ),
          if (note != null) Text(note, style: text.bodySmall),
        ],
      ),
    );
  }
}
