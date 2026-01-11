import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 予算管理プロバイダー
class BudgetProvider with ChangeNotifier {
  static const String _budgetKey = 'monthly_budget';
  static const String _budgetNotificationKey = 'budget_notification_enabled';
  static const String _budgetWarningThresholdKey = 'budget_warning_threshold';
  
  double _monthlyBudget = 100000.0; // デフォルト予算: 10万円
  bool _notificationEnabled = true;
  double _warningThreshold = 0.8; // 80%で警告
  bool _isLoading = false;

  // Getters
  double get monthlyBudget => _monthlyBudget;
  bool get notificationEnabled => _notificationEnabled;
  double get warningThreshold => _warningThreshold;
  bool get isLoading => _isLoading;

  /// 予算の進捗率を計算
  double getBudgetProgress(double currentSpending) {
    if (_monthlyBudget <= 0) return 0.0;
    return (currentSpending / _monthlyBudget).clamp(0.0, 1.0);
  }

  /// 予算の残高を計算
  double getBudgetRemaining(double currentSpending) {
    return (_monthlyBudget - currentSpending).clamp(0.0, double.infinity);
  }

  /// 予算が警告レベルに達しているかチェック
  bool isWarningLevel(double currentSpending) {
    return getBudgetProgress(currentSpending) >= _warningThreshold;
  }

  /// 予算が超過しているかチェック
  bool isOverBudget(double currentSpending) {
    return currentSpending > _monthlyBudget;
  }

  /// 初期化
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      _monthlyBudget = prefs.getDouble(_budgetKey) ?? 100000.0;
      _notificationEnabled = prefs.getBool(_budgetNotificationKey) ?? true;
      _warningThreshold = prefs.getDouble(_budgetWarningThresholdKey) ?? 0.8;
    } catch (e) {
      debugPrint('予算設定の読み込みエラー: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// 月間予算を設定
  Future<void> setMonthlyBudget(double budget) async {
    if (budget < 0) {
      throw ArgumentError('予算は0以上である必要があります');
    }
    
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_budgetKey, budget);
      _monthlyBudget = budget;
      notifyListeners();
    } catch (e) {
      debugPrint('予算設定の保存エラー: $e');
      throw Exception('予算の設定に失敗しました');
    }
  }

  /// 通知設定を変更
  Future<void> setNotificationEnabled(bool enabled) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_budgetNotificationKey, enabled);
      _notificationEnabled = enabled;
      notifyListeners();
    } catch (e) {
      debugPrint('通知設定の保存エラー: $e');
      throw Exception('通知設定の変更に失敗しました');
    }
  }

  /// 警告閾値を設定
  Future<void> setWarningThreshold(double threshold) async {
    if (threshold < 0.0 || threshold > 1.0) {
      throw ArgumentError('警告閾値は0.0〜1.0の範囲である必要があります');
    }
    
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_budgetWarningThresholdKey, threshold);
      _warningThreshold = threshold;
      notifyListeners();
    } catch (e) {
      debugPrint('警告閾値設定の保存エラー: $e');
      throw Exception('警告閾値の設定に失敗しました');
    }
  }

  /// 設定をリセット
  Future<void> resetToDefaults() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_budgetKey);
      await prefs.remove(_budgetNotificationKey);
      await prefs.remove(_budgetWarningThresholdKey);
      
      _monthlyBudget = 100000.0;
      _notificationEnabled = true;
      _warningThreshold = 0.8;
      
      notifyListeners();
    } catch (e) {
      debugPrint('設定リセットエラー: $e');
      throw Exception('設定のリセットに失敗しました');
    }
  }
}
