import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/subscription.dart';
import '../services/database_service.dart';

/// サブスクリプション管理用Provider
class SubscriptionProvider with ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  final Uuid _uuid = const Uuid();

  List<Subscription> _subscriptions = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<Subscription> get subscriptions => _subscriptions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// アクティブなサブスクリプションのみを取得
  List<Subscription> get activeSubscriptions {
    return _subscriptions
        .where((sub) => sub.status == SubscriptionStatus.active)
        .toList();
  }

  /// キャンセル済みのサブスクリプションのみを取得
  List<Subscription> get cancelledSubscriptions {
    return _subscriptions
        .where((sub) => sub.status == SubscriptionStatus.cancelled)
        .toList();
  }

  /// 月額換算の合計金額を取得
  double get totalMonthlyAmount {
    return activeSubscriptions.fold(0.0, (sum, sub) => sum + sub.monthlyPrice);
  }

  /// 年額合計金額を取得
  double get totalYearlyAmount {
    return totalMonthlyAmount * 12;
  }

  /// カテゴリ別のサブスクリプション数を取得
  Map<SubscriptionCategory, int> get subscriptionsByCategory {
    final result = <SubscriptionCategory, int>{};
    for (final category in SubscriptionCategory.values) {
      result[category] = activeSubscriptions
          .where((sub) => sub.category == category)
          .length;
    }
    return result;
  }

  /// カテゴリ別の月額合計を取得
  Map<SubscriptionCategory, double> get monthlyAmountByCategory {
    final result = <SubscriptionCategory, double>{};
    for (final category in SubscriptionCategory.values) {
      result[category] = activeSubscriptions
          .where((sub) => sub.category == category)
          .fold(0.0, (sum, sub) => sum + sub.monthlyPrice);
    }
    return result;
  }

  /// 初期化
  Future<void> initialize() async {
    await loadSubscriptions();
  }

  /// すべてのサブスクリプションを読み込み
  Future<void> loadSubscriptions() async {
    _setLoading(true);
    _clearError();

    try {
      _subscriptions = await _databaseService.getAllSubscriptions();
      notifyListeners();
    } catch (e) {
      _setError('サブスクリプションの読み込みに失敗しました: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// サブスクリプションを追加（Subscriptionオブジェクト版）
  Future<void> addSubscription(Subscription subscription) async {
    _clearError();

    try {
      final now = DateTime.now();
      final newSubscription = subscription.copyWith(
        id: _uuid.v4(),
        createdAt: now,
        updatedAt: now,
      );

      await _databaseService.insertSubscription(newSubscription);
      _subscriptions.add(newSubscription);
      notifyListeners();
    } catch (e) {
      _setError('サブスクリプションの追加に失敗しました: $e');
      rethrow;
    }
  }

  /// サブスクリプションを追加（引数版）
  Future<bool> addSubscriptionWithParams({
    required String name,
    required double price,
    String currency = 'JPY',
    required BillingCycle billingCycle,
    int? customCycleDays,
    required DateTime startDate,
    required SubscriptionCategory category,
    SubscriptionStatus status = SubscriptionStatus.active,
    String? memo,
  }) async {
    _clearError();

    try {
      final now = DateTime.now();
      final nextBillingDate = _calculateNextBillingDate(
        startDate,
        billingCycle,
        customCycleDays,
      );

      final subscription = Subscription(
        id: _uuid.v4(),
        name: name,
        price: price,
        currency: currency,
        billingCycle: billingCycle,
        customCycleDays: customCycleDays,
        startDate: startDate,
        nextBillingDate: nextBillingDate,
        category: category,
        status: status,
        memo: memo,
        createdAt: now,
        updatedAt: now,
      );

      await _databaseService.insertSubscription(subscription);
      _subscriptions.add(subscription);
      notifyListeners();
      return true;
    } catch (e) {
      _setError('サブスクリプションの追加に失敗しました: $e');
      return false;
    }
  }

  /// サブスクリプションを更新
  Future<void> updateSubscription(Subscription updatedSubscription) async {
    _clearError();

    try {
      final subscription = updatedSubscription.copyWith(
        updatedAt: DateTime.now(),
      );

      await _databaseService.updateSubscription(subscription);
      
      final index = _subscriptions.indexWhere((sub) => sub.id == subscription.id);
      if (index != -1) {
        _subscriptions[index] = subscription;
        notifyListeners();
      }
    } catch (e) {
      _setError('サブスクリプションの更新に失敗しました: $e');
      rethrow;
    }
  }

  /// サブスクリプションを削除
  Future<void> deleteSubscription(String id) async {
    _clearError();

    try {
      await _databaseService.deleteSubscription(id);
      _subscriptions.removeWhere((sub) => sub.id == id);
      notifyListeners();
    } catch (e) {
      _setError('サブスクリプションの削除に失敗しました: $e');
      rethrow;
    }
  }

  /// サブスクリプションの状態を変更（契約中⇔解約済み）
  Future<void> toggleSubscriptionStatus(String id) async {
    final subscription = _subscriptions.firstWhere((sub) => sub.id == id);
    final newStatus = subscription.status == SubscriptionStatus.active
        ? SubscriptionStatus.cancelled
        : SubscriptionStatus.active;

    await updateSubscription(
      subscription.copyWith(status: newStatus),
    );
  }

  /// 特定の期間のサブスクリプション支払いを取得
  Future<List<Subscription>> getSubscriptionsInDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      return await _databaseService.getSubscriptionsInDateRange(
        startDate,
        endDate,
      );
    } catch (e) {
      _setError('期間指定でのサブスクリプション取得に失敗しました: $e');
      return [];
    }
  }

  /// 次回請求日を計算
  DateTime _calculateNextBillingDate(
    DateTime startDate,
    BillingCycle billingCycle,
    int? customCycleDays,
  ) {
    final now = DateTime.now();
    DateTime nextDate = startDate;

    // 開始日が過去の場合、次回請求日を現在日時以降に調整
    while (nextDate.isBefore(now)) {
      switch (billingCycle) {
        case BillingCycle.monthly:
          nextDate = DateTime(
            nextDate.year,
            nextDate.month + 1,
            nextDate.day,
          );
          break;
        case BillingCycle.yearly:
          nextDate = DateTime(
            nextDate.year + 1,
            nextDate.month,
            nextDate.day,
          );
          break;
        case BillingCycle.custom:
          if (customCycleDays != null) {
            nextDate = nextDate.add(Duration(days: customCycleDays));
          }
          break;
      }
    }

    return nextDate;
  }

  /// ローディング状態を設定
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  /// エラーメッセージを設定
  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  /// エラーメッセージをクリア
  void _clearError() {
    _errorMessage = null;
  }

  /// エラーメッセージをクリア（外部からの呼び出し用）
  void clearError() {
    _clearError();
    notifyListeners();
  }
}
