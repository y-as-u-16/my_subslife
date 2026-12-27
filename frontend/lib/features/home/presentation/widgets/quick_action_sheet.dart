import 'package:flutter/material.dart';
import 'package:subslife/core/l10n/l10n.dart';
import 'package:subslife/core/widgets/list_row.dart';

/// サブスクと支出のどちらを追加するかを選ぶ。
class QuickActionSheet extends StatelessWidget {
  const QuickActionSheet({
    required this.onAddSubscription,
    required this.onAddExpense,
    super.key,
  });

  final VoidCallback onAddSubscription;
  final VoidCallback onAddExpense;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    // シートを閉じてから、選んだフォームを開く。
    void choose(VoidCallback open) {
      Navigator.pop(context);
      open();
    }

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                l10n.homeAddTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            ListRow(
              leading: const RowCircle.icon(Icons.autorenew_rounded),
              title: l10n.homeAddSubscription,
              subtitle: l10n.homeAddSubscriptionHint,
              onTap: () => choose(onAddSubscription),
            ),
            ListRow(
              leading: const RowCircle.icon(Icons.receipt_long_outlined),
              title: l10n.homeAddExpense,
              subtitle: l10n.homeAddExpenseHint,
              onTap: () => choose(onAddExpense),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
