import 'dart:math';

import 'package:subslife/core/money/currency.dart';

class BudgetSettings {
  const BudgetSettings({
    double? monthlyBudget,
    this.currency = Currency.jpy,
    this.warningThreshold = 0.8,
  }) : _enteredBudget = monthlyBudget;

  /// 自分で決めた予算。まだ決めていなければ null。
  final double? _enteredBudget;

  /// 予算の通貨。合計の通貨と同じものを使う。
  final Currency currency;

  double get monthlyBudget =>
      _enteredBudget ??
      switch (currency) {
        Currency.jpy => 100000,
        Currency.usd => 600,
      };

  /// 予算に対する割合。0.8 なら 80% に達したときに警告する。
  final double warningThreshold;

  double progressOf(double spending) {
    if (monthlyBudget <= 0) return 0;
    return (spending / monthlyBudget).clamp(0.0, 1.0);
  }

  bool isWarning(double spending) => progressOf(spending) >= warningThreshold;

  /// 画面に出る桁で比べる。小数の計算の誤差で「0 だけ超過」にしないため。
  bool isExceededBy(double spending) =>
      _roundedUnits(spending) > _roundedUnits(monthlyBudget);

  int _roundedUnits(double amount) =>
      (amount * pow(10, currency.decimalDigits)).round();

  BudgetSettings copyWith({
    double? monthlyBudget,
    Currency? currency,
    double? warningThreshold,
  }) => BudgetSettings(
    monthlyBudget: monthlyBudget ?? _enteredBudget,
    currency: currency ?? this.currency,
    warningThreshold: warningThreshold ?? this.warningThreshold,
  );
}
