import 'package:subslife/features/expense/domain/expense_entry.dart';

/// 真偽値は SQLite に合わせて 0 / 1 で保存する。Firestore も同じ形で持っている。
Map<String, Object?> expenseToMap(ExpenseEntry expense) => {
  'id': expense.id,
  'amount': expense.amount,
  'category': expense.category.value,
  'description': expense.description,
  'date': expense.date.toIso8601String(),
  'isSubscription': expense.isSubscription ? 1 : 0,
  'subscriptionId': expense.subscriptionId,
  'aiSuggested': expense.aiSuggested ? 1 : 0,
  'createdAt': expense.createdAt.toIso8601String(),
};

ExpenseEntry expenseFromMap(Map<String, Object?> map) => ExpenseEntry(
  id: map['id'] as String,
  amount: (map['amount'] as num).toDouble(),
  category: ExpenseCategory.values.firstWhere(
    (category) => category.value == map['category'],
    orElse: () => ExpenseCategory.other,
  ),
  description: map['description'] as String,
  date: DateTime.parse(map['date'] as String),
  isSubscription: _toBool(map['isSubscription']),
  subscriptionId: map['subscriptionId'] as String?,
  aiSuggested: _toBool(map['aiSuggested']),
  createdAt: DateTime.parse(map['createdAt'] as String),
);

bool _toBool(Object? value) =>
    value is int ? value == 1 : value as bool? ?? false;
