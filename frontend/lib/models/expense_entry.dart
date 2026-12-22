/// 家計簿のカテゴリ
enum ExpenseCategory {
  food('food', '食費'),
  transport('transport', '交通費'),
  entertainment('entertainment', 'エンタメ'),
  shopping('shopping', '買い物'),
  utility('utility', '光熱費'),
  medical('medical', '医療費'),
  education('education', '教育費'),
  subscription('subscription', 'サブスク'),
  other('other', 'その他');

  const ExpenseCategory(this.value, this.displayName);

  final String value;
  final String displayName;
}

/// 家計簿エントリーモデル
class ExpenseEntry {
  final String id;
  final double amount;
  final ExpenseCategory category;
  final String description;
  final DateTime date;
  final bool isSubscription; // サブスク由来の支出かどうか
  final String? subscriptionId; // サブスク由来の場合のサブスクID
  final bool aiSuggested; // AI提案によるカテゴリか
  final DateTime createdAt;

  ExpenseEntry({
    required this.id,
    required this.amount,
    required this.category,
    required this.description,
    required this.date,
    this.isSubscription = false,
    this.subscriptionId,
    this.aiSuggested = false,
    required this.createdAt,
  });

  /// JSONからExpenseEntryオブジェクトを作成
  factory ExpenseEntry.fromJson(Map<String, dynamic> json) {
    return ExpenseEntry(
      id: json['id'] as String,
      amount: (json['amount'] as num).toDouble(),
      category: ExpenseCategory.values.firstWhere(
        (e) => e.value == json['category'],
        orElse: () => ExpenseCategory.other,
      ),
      description: json['description'] as String,
      date: DateTime.parse(json['date'] as String),
      isSubscription:
          (json['isSubscription'] is int
              ? json['isSubscription'] == 1
              : json['isSubscription'] as bool?) ??
          false,
      subscriptionId: json['subscriptionId'] as String?,
      aiSuggested:
          (json['aiSuggested'] is int
              ? json['aiSuggested'] == 1
              : json['aiSuggested'] as bool?) ??
          false,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  /// ExpenseEntryオブジェクトをJSONに変換
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'category': category.value,
      'description': description,
      'date': date.toIso8601String(),
      'isSubscription': isSubscription,
      'subscriptionId': subscriptionId,
      'aiSuggested': aiSuggested,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  /// データベース用のMapに変換
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'category': category.value,
      'description': description,
      'date': date.toIso8601String(),
      'isSubscription': isSubscription ? 1 : 0, // SQLite用にint型に変換
      'subscriptionId': subscriptionId,
      'aiSuggested': aiSuggested ? 1 : 0, // SQLite用にint型に変換
      'createdAt': createdAt.toIso8601String(),
    };
  }

  /// ExpenseEntryオブジェクトをコピーして新しいオブジェクトを作成
  ExpenseEntry copyWith({
    String? id,
    double? amount,
    ExpenseCategory? category,
    String? description,
    DateTime? date,
    bool? isSubscription,
    String? subscriptionId,
    bool? aiSuggested,
    DateTime? createdAt,
  }) {
    return ExpenseEntry(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      description: description ?? this.description,
      date: date ?? this.date,
      isSubscription: isSubscription ?? this.isSubscription,
      subscriptionId: subscriptionId ?? this.subscriptionId,
      aiSuggested: aiSuggested ?? this.aiSuggested,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is ExpenseEntry && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'ExpenseEntry(id: $id, amount: $amount, category: $category, description: $description)';
  }
}
