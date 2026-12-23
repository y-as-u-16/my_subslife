import 'package:flutter/material.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/features/expense/presentation/expense_style.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';
import 'package:subslife/features/subscription/presentation/subscription_style.dart';

/// グラフと一覧に出す、カテゴリ 1 つ分の金額。
class CategoryAmount {
  const CategoryAmount({
    required this.label,
    required this.color,
    required this.icon,
    required this.amount,
  });

  factory CategoryAmount.ofSubscription(
    SubscriptionCategory category,
    double amount,
  ) => CategoryAmount(
    label: category.displayName,
    color: category.color,
    icon: category.icon,
    amount: amount,
  );

  factory CategoryAmount.ofExpense(ExpenseCategory category, double amount) =>
      CategoryAmount(
        label: category.displayName,
        color: category.color,
        icon: category.icon,
        amount: amount,
      );

  final String label;
  final Color color;
  final IconData icon;
  final double amount;
}

extension CategoryAmounts on Iterable<CategoryAmount> {
  double get total => fold(0, (sum, item) => sum + item.amount);
}
