import 'package:flutter/material.dart';
import 'package:subslife/core/widgets/list_row.dart';

/// いくつかの中から 1 つを選ぶ一覧の、1 行。選んだ行は左の丸がチェックになる。
class ChoiceRow extends StatelessWidget {
  const ChoiceRow({
    required this.icon,
    required this.title,
    required this.isSelected,
    required this.onTap,
    this.trailing,
    super.key,
  });

  final IconData icon;
  final String title;
  final bool isSelected;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      selected: isSelected,
      child: ListRow(
        leading: RowCircle.icon(isSelected ? Icons.check_rounded : icon),
        title: title,
        trailing: trailing,
        onTap: onTap,
      ),
    ),
  );
}
