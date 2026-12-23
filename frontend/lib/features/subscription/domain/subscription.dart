enum BillingCycle {
  monthly('monthly', '月額'),
  yearly('yearly', '年額'),
  custom('custom', 'カスタム');

  const BillingCycle(this.value, this.displayName);

  /// 保存に使う値。既存のデータを読むため変えられない。
  final String value;
  final String displayName;

  String get shortName => switch (this) {
    BillingCycle.monthly => '月',
    BillingCycle.yearly => '年',
    BillingCycle.custom => 'カスタム',
  };
}

enum SubscriptionCategory {
  entertainment('entertainment', 'エンタメ'),
  work('work', '仕事'),
  lifestyle('lifestyle', '生活'),
  education('education', '教育'),
  health('health', '健康'),
  other('other', 'その他');

  const SubscriptionCategory(this.value, this.displayName);

  /// 保存に使う値。既存のデータを読むため変えられない。
  final String value;
  final String displayName;
}

enum SubscriptionStatus {
  active('active', '契約中'),
  cancelled('cancelled', '解約済み'),
  trial('trial', '無料トライアル中');

  const SubscriptionStatus(this.value, this.displayName);

  /// 保存に使う値。既存のデータを読むため変えられない。
  final String value;
  final String displayName;
}

class Subscription {
  const Subscription({
    required this.id,
    required this.name,
    required this.price,
    required this.billingCycle,
    required this.startDate,
    required this.nextBillingDate,
    required this.category,
    required this.createdAt,
    required this.updatedAt,
    this.currency = 'JPY',
    this.customCycleDays,
    this.status = SubscriptionStatus.active,
    this.memo,
  });

  static const _daysPerMonth = 30.0;

  final String id;
  final String name;
  final double price;
  final String currency;
  final BillingCycle billingCycle;

  /// [billingCycle] が [BillingCycle.custom] のときだけ入る。
  final int? customCycleDays;

  final DateTime startDate;
  final DateTime nextBillingDate;
  final SubscriptionCategory category;
  final SubscriptionStatus status;
  final String? memo;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// 1 か月あたりに直した金額。
  double get monthlyPrice {
    final days = customCycleDays;
    return switch (billingCycle) {
      BillingCycle.monthly => price,
      BillingCycle.yearly => price / 12,
      BillingCycle.custom =>
        days == null ? price : price / (days / _daysPerMonth),
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Subscription && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
