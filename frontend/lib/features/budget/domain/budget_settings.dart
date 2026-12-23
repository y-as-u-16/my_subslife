class BudgetSettings {
  const BudgetSettings({
    this.monthlyBudget = 100000,
    this.isNotificationEnabled = true,
    this.warningThreshold = 0.8,
  });

  final double monthlyBudget;
  final bool isNotificationEnabled;

  /// 予算に対する割合。0.8 なら 80% に達したときに警告する。
  final double warningThreshold;

  double progressOf(double spending) {
    if (monthlyBudget <= 0) return 0;
    return (spending / monthlyBudget).clamp(0.0, 1.0);
  }

  bool isWarning(double spending) => progressOf(spending) >= warningThreshold;

  bool isExceededBy(double spending) => spending > monthlyBudget;

  BudgetSettings copyWith({
    double? monthlyBudget,
    bool? isNotificationEnabled,
    double? warningThreshold,
  }) => BudgetSettings(
    monthlyBudget: monthlyBudget ?? this.monthlyBudget,
    isNotificationEnabled: isNotificationEnabled ?? this.isNotificationEnabled,
    warningThreshold: warningThreshold ?? this.warningThreshold,
  );
}
