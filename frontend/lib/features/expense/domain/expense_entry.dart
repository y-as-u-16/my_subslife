enum ExpenseCategory {
  food('food'),
  transport('transport'),
  entertainment('entertainment'),
  shopping('shopping'),
  utility('utility'),
  medical('medical'),
  education('education'),
  subscription('subscription'),
  other('other');

  const ExpenseCategory(this.value);

  /// 保存に使う値。既存のデータを読むため変えられない。
  final String value;
}

class ExpenseEntry {
  const ExpenseEntry({
    required this.id,
    required this.amount,
    required this.category,
    required this.description,
    required this.date,
    required this.createdAt,
    this.isSubscription = false,
    this.subscriptionId,
    this.aiSuggested = false,
  });

  final String id;
  final double amount;
  final ExpenseCategory category;
  final String description;
  final DateTime date;

  /// サブスクの支払いとして記録されたものか。
  final bool isSubscription;

  final String? subscriptionId;

  /// カテゴリを AI が提案したか。
  final bool aiSuggested;

  final DateTime createdAt;

  ExpenseEntry copyWith({
    double? amount,
    ExpenseCategory? category,
    String? description,
    DateTime? date,
  }) => ExpenseEntry(
    id: id,
    amount: amount ?? this.amount,
    category: category ?? this.category,
    description: description ?? this.description,
    date: date ?? this.date,
    createdAt: createdAt,
    isSubscription: isSubscription,
    subscriptionId: subscriptionId,
    aiSuggested: aiSuggested,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is ExpenseEntry && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
