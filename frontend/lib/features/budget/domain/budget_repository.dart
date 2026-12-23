import 'package:subslife/features/budget/domain/budget_settings.dart';

/// 予算設定の正本。
abstract interface class BudgetRepository {
  BudgetSettings get settings;

  bool get isLoading;

  Stream<void> get changes;

  /// 読み込めないときは、今の設定のまま動き続ける。
  Future<void> load();

  /// 負の値には [ArgumentError]、保存の失敗には [Exception] を投げる。
  Future<void> setMonthlyBudget(double budget);

  Future<void> setNotificationEnabled({required bool isEnabled});

  /// 0〜1 の範囲外には [ArgumentError]、保存の失敗には [Exception] を投げる。
  Future<void> setWarningThreshold(double threshold);
}
