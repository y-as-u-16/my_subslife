import 'package:flutter/widgets.dart';
import 'package:subslife/core/l10n/l10n.dart';
import 'package:subslife/core/money/money.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/features/expense/presentation/expense_labels.dart';
import 'package:subslife/features/expense/presentation/expense_style.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';
import 'package:subslife/features/subscription/presentation/subscription_labels.dart';
import 'package:subslife/features/subscription/presentation/subscription_style.dart';

/// 分析の一覧に出す、カテゴリ 1 つ分の金額。
class CategoryAmount {
  const CategoryAmount({
    required this.label,
    required this.icon,
    required this.amount,
  });

  factory CategoryAmount.ofSubscription(
    AppLocalizations l10n,
    SubscriptionCategory category,
    Money amount,
  ) => CategoryAmount(
    label: category.label(l10n),
    icon: category.icon,
    amount: amount,
  );

  factory CategoryAmount.ofExpense(
    AppLocalizations l10n,
    ExpenseCategory category,
    Money amount,
  ) => CategoryAmount(
    label: category.label(l10n),
    icon: category.icon,
    amount: amount,
  );

  final String label;
  final IconData icon;
  final Money amount;
}

extension CategoryAmounts on Iterable<CategoryAmount> {
  double get total => fold(0, (sum, item) => sum + item.amount.amount);
}
