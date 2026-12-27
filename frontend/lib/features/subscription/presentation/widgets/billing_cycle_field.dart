import 'package:flutter/material.dart';
import 'package:subslife/core/l10n/l10n.dart';
import 'package:subslife/core/widgets/choice_pills.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';
import 'package:subslife/features/subscription/presentation/subscription_labels.dart';

class BillingCycleField extends StatelessWidget {
  const BillingCycleField({
    required this.selected,
    required this.onSelected,
    required this.customDaysField,
    super.key,
  });

  final BillingCycle selected;
  final ValueChanged<BillingCycle> onSelected;

  /// 「カスタム」を選んだときだけ、下に出す。
  final Widget customDaysField;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ChoicePills(
        values: BillingCycle.values,
        selected: selected,
        labelOf: (cycle) => cycle.label(context.l10n),
        onSelected: onSelected,
      ),
      if (selected == BillingCycle.custom) ...[
        const SizedBox(height: 12),
        customDaysField,
      ],
    ],
  );
}
