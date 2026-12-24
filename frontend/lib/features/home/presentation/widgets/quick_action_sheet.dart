import 'package:flutter/material.dart';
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
                '新規追加',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            ListRow(
              leading: const RowCircle.icon(Icons.autorenew_rounded),
              title: 'サブスク',
              subtitle: '毎月・毎年など、くり返し払うもの',
              onTap: () => choose(onAddSubscription),
            ),
            ListRow(
              leading: const RowCircle.icon(Icons.receipt_long_outlined),
              title: '支出',
              subtitle: '1回だけの買い物や食事など',
              onTap: () => choose(onAddExpense),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
