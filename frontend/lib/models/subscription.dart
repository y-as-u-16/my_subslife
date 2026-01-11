/// サブスクリプションの支払い周期
enum BillingCycle {
  monthly('monthly', '月額', 1),
  yearly('yearly', '年額', 12),
  custom('custom', 'カスタム', 0);

  const BillingCycle(this.value, this.displayName, this.months);
  
  final String value;
  final String displayName;
  final int months; // 月数（カスタムの場合は0）

  /// 短縮名を取得
  String get shortName {
    switch (this) {
      case BillingCycle.monthly:
        return '月';
      case BillingCycle.yearly:
        return '年';
      case BillingCycle.custom:
        return 'カスタム';
    }
  }
}

/// サブスクリプションのカテゴリ
enum SubscriptionCategory {
  entertainment('entertainment', 'エンタメ'),
  work('work', '仕事'),
  lifestyle('lifestyle', '生活'),
  education('education', '教育'),
  health('health', '健康'),
  other('other', 'その他');

  const SubscriptionCategory(this.value, this.displayName);
  
  final String value;
  final String displayName;
}

/// サブスクリプションの状態
enum SubscriptionStatus {
  active('active', '契約中'),
  cancelled('cancelled', '解約済み'),
  trial('trial', '無料トライアル中');

  const SubscriptionStatus(this.value, this.displayName);
  
  final String value;
  final String displayName;
}

/// サブスクリプションモデル
class Subscription {
  final String id;
  final String name;
  final double price;
  final String currency;
  final BillingCycle billingCycle;
  final int? customCycleDays; // カスタム周期の日数
  final DateTime startDate;
  final DateTime nextBillingDate;
  final SubscriptionCategory category;
  final SubscriptionStatus status;
  final String? memo;
  final DateTime createdAt;
  final DateTime updatedAt;

  Subscription({
    required this.id,
    required this.name,
    required this.price,
    this.currency = 'JPY',
    required this.billingCycle,
    this.customCycleDays,
    required this.startDate,
    required this.nextBillingDate,
    required this.category,
    this.status = SubscriptionStatus.active,
    this.memo,
    required this.createdAt,
    required this.updatedAt,
  });

  /// JSONからSubscriptionオブジェクトを作成
  factory Subscription.fromJson(Map<String, dynamic> json) {
    return Subscription(
      id: json['id'] as String,
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'JPY',
      billingCycle: BillingCycle.values.firstWhere(
        (e) => e.value == json['billingCycle'],
        orElse: () => BillingCycle.monthly,
      ),
      customCycleDays: json['customCycleDays'] as int?,
      startDate: DateTime.parse(json['startDate'] as String),
      nextBillingDate: DateTime.parse(json['nextBillingDate'] as String),
      category: SubscriptionCategory.values.firstWhere(
        (e) => e.value == json['category'],
        orElse: () => SubscriptionCategory.other,
      ),
      status: SubscriptionStatus.values.firstWhere(
        (e) => e.value == json['status'],
        orElse: () => SubscriptionStatus.active,
      ),
      memo: json['memo'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  /// SubscriptionオブジェクトをJSONに変換
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'currency': currency,
      'billingCycle': billingCycle.value,
      'customCycleDays': customCycleDays,
      'startDate': startDate.toIso8601String(),
      'nextBillingDate': nextBillingDate.toIso8601String(),
      'category': category.value,
      'status': status.value,
      'memo': memo,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  /// データベース用のMapに変換
  Map<String, dynamic> toMap() {
    return toJson();
  }

  /// Subscriptionオブジェクトをコピーして新しいオブジェクトを作成
  Subscription copyWith({
    String? id,
    String? name,
    double? price,
    String? currency,
    BillingCycle? billingCycle,
    int? customCycleDays,
    DateTime? startDate,
    DateTime? nextBillingDate,
    SubscriptionCategory? category,
    SubscriptionStatus? status,
    String? memo,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Subscription(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      currency: currency ?? this.currency,
      billingCycle: billingCycle ?? this.billingCycle,
      customCycleDays: customCycleDays ?? this.customCycleDays,
      startDate: startDate ?? this.startDate,
      nextBillingDate: nextBillingDate ?? this.nextBillingDate,
      category: category ?? this.category,
      status: status ?? this.status,
      memo: memo ?? this.memo,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// 次回請求日を計算
  DateTime calculateNextBillingDate() {
    switch (billingCycle) {
      case BillingCycle.monthly:
        return DateTime(
          nextBillingDate.year,
          nextBillingDate.month + 1,
          nextBillingDate.day,
        );
      case BillingCycle.yearly:
        return DateTime(
          nextBillingDate.year + 1,
          nextBillingDate.month,
          nextBillingDate.day,
        );
      case BillingCycle.custom:
        if (customCycleDays != null) {
          return nextBillingDate.add(Duration(days: customCycleDays!));
        }
        return nextBillingDate;
    }
  }

  /// 月額換算の金額を取得
  double get monthlyPrice {
    switch (billingCycle) {
      case BillingCycle.monthly:
        return price;
      case BillingCycle.yearly:
        return price / 12;
      case BillingCycle.custom:
        if (customCycleDays != null) {
          return price / (customCycleDays! / 30.0);
        }
        return price;
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    
    return other is Subscription && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Subscription(id: $id, name: $name, price: $price, billingCycle: $billingCycle)';
  }
}
