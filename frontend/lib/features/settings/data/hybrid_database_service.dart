import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/core/database/database_service.dart';
import 'package:subslife/features/settings/data/cloud_database_service.dart';

/// ローカルとクラウドの両方に対応した統合データベースサービス
class HybridDatabaseService {
  static final HybridDatabaseService _instance =
      HybridDatabaseService._internal();
  factory HybridDatabaseService() => _instance;
  HybridDatabaseService._internal();

  final DatabaseService _localDb = DatabaseService();
  final CloudDatabaseService _cloudDb = CloudDatabaseService();

  static const String _prefKey = 'cloud_sync_enabled';
  bool _isCloudSyncEnabled = false;
  bool _isInitialized = false;

  /// サービスを初期化
  Future<void> initialize() async {
    if (_isInitialized) return;

    final prefs = await SharedPreferences.getInstance();
    _isCloudSyncEnabled = prefs.getBool(_prefKey) ?? false;

    // クラウド同期が有効な場合、匿名ログインを実行
    if (_isCloudSyncEnabled && !_cloudDb.isLoggedIn) {
      try {
        await _cloudDb.signInAnonymously();
        await _cloudDb.enableOfflinePersistence();
      } catch (e) {
        if (kDebugMode) {
          print('クラウド初期化エラー: $e');
        }
        // エラーが発生した場合はローカルのみで動作
        _isCloudSyncEnabled = false;
        await _setCloudSyncEnabled(false);
      }
    }

    _isInitialized = true;
  }

  /// クラウド同期の有効/無効を設定
  Future<void> setCloudSyncEnabled(bool enabled) async {
    await _setCloudSyncEnabled(enabled);

    if (enabled && !_cloudDb.isLoggedIn) {
      try {
        await _cloudDb.signInAnonymously();
        await _cloudDb.enableOfflinePersistence();
        // ローカルデータをクラウドに同期
        await _syncLocalToCloud();
      } catch (e) {
        throw Exception('クラウド同期の有効化に失敗しました: $e');
      }
    }
  }

  Future<void> _setCloudSyncEnabled(bool enabled) async {
    _isCloudSyncEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefKey, enabled);
  }

  /// クラウド同期の状態を取得
  bool get isCloudSyncEnabled => _isCloudSyncEnabled;

  /// ローカルデータをクラウドに同期
  Future<void> _syncLocalToCloud() async {
    if (!_isCloudSyncEnabled || !_cloudDb.isLoggedIn) return;

    try {
      final localSubscriptions = await _localDb.getAllSubscriptions();
      final localExpenses = await _localDb.getAllExpenseEntries();
      await _cloudDb.syncLocalToCloud(localSubscriptions, localExpenses);
    } catch (e) {
      if (kDebugMode) {
        print('ローカルからクラウドへの同期エラー: $e');
      }
    }
  }

  // ================== サブスクリプション関連 ==================

  /// サブスクリプションを挿入
  Future<void> insertSubscription(Subscription subscription) async {
    await _localDb.insertSubscription(subscription);

    if (_isCloudSyncEnabled && _cloudDb.isLoggedIn) {
      try {
        await _cloudDb.insertSubscription(subscription);
      } catch (e) {
        if (kDebugMode) {
          print('クラウドへのサブスクリプション保存エラー: $e');
        }
      }
    }
  }

  /// すべてのサブスクリプションを取得
  Future<List<Subscription>> getAllSubscriptions() async {
    if (_isCloudSyncEnabled && _cloudDb.isLoggedIn) {
      try {
        return await _cloudDb.getAllSubscriptions();
      } catch (e) {
        if (kDebugMode) {
          print('クラウドからのサブスクリプション取得エラー: $e');
        }
      }
    }
    return await _localDb.getAllSubscriptions();
  }

  /// アクティブなサブスクリプションを取得
  Future<List<Subscription>> getActiveSubscriptions() async {
    if (_isCloudSyncEnabled && _cloudDb.isLoggedIn) {
      try {
        return await _cloudDb.getActiveSubscriptions();
      } catch (e) {
        if (kDebugMode) {
          print('クラウドからのアクティブサブスクリプション取得エラー: $e');
        }
      }
    }
    return await _localDb.getActiveSubscriptions();
  }

  /// サブスクリプションをIDで取得
  Future<Subscription?> getSubscriptionById(String id) async {
    if (_isCloudSyncEnabled && _cloudDb.isLoggedIn) {
      try {
        return await _cloudDb.getSubscriptionById(id);
      } catch (e) {
        if (kDebugMode) {
          print('クラウドからのサブスクリプション取得エラー: $e');
        }
      }
    }
    return await _localDb.getSubscriptionById(id);
  }

  /// サブスクリプションを更新
  Future<void> updateSubscription(Subscription subscription) async {
    await _localDb.updateSubscription(subscription);

    if (_isCloudSyncEnabled && _cloudDb.isLoggedIn) {
      try {
        await _cloudDb.updateSubscription(subscription);
      } catch (e) {
        if (kDebugMode) {
          print('クラウドでのサブスクリプション更新エラー: $e');
        }
      }
    }
  }

  /// サブスクリプションを削除
  Future<void> deleteSubscription(String id) async {
    await _localDb.deleteSubscription(id);

    if (_isCloudSyncEnabled && _cloudDb.isLoggedIn) {
      try {
        await _cloudDb.deleteSubscription(id);
      } catch (e) {
        if (kDebugMode) {
          print('クラウドでのサブスクリプション削除エラー: $e');
        }
      }
    }
  }

  /// 特定の日付範囲のサブスクリプション請求を取得
  Future<List<Subscription>> getSubscriptionsInDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    if (_isCloudSyncEnabled && _cloudDb.isLoggedIn) {
      try {
        return await _cloudDb.getSubscriptionsInDateRange(startDate, endDate);
      } catch (e) {
        if (kDebugMode) {
          print('クラウドからの日付範囲サブスクリプション取得エラー: $e');
        }
      }
    }
    return await _localDb.getSubscriptionsInDateRange(startDate, endDate);
  }

  /// サブスクリプションのリアルタイム変更を監視
  Stream<List<Subscription>> watchSubscriptions() {
    if (_isCloudSyncEnabled && _cloudDb.isLoggedIn) {
      return _cloudDb.watchSubscriptions();
    }
    // ローカルDBの場合は定期的に更新をチェック
    return Stream.periodic(
      Duration(seconds: 1),
    ).asyncMap((_) => getAllSubscriptions());
  }

  // ================== 家計簿エントリー関連 ==================

  /// 家計簿エントリーを挿入
  Future<void> insertExpenseEntry(ExpenseEntry entry) async {
    await _localDb.insertExpenseEntry(entry);

    if (_isCloudSyncEnabled && _cloudDb.isLoggedIn) {
      try {
        await _cloudDb.insertExpenseEntry(entry);
      } catch (e) {
        if (kDebugMode) {
          print('クラウドへの家計簿エントリー保存エラー: $e');
        }
      }
    }
  }

  /// すべての家計簿エントリーを取得
  Future<List<ExpenseEntry>> getAllExpenseEntries() async {
    if (_isCloudSyncEnabled && _cloudDb.isLoggedIn) {
      try {
        return await _cloudDb.getAllExpenseEntries();
      } catch (e) {
        if (kDebugMode) {
          print('クラウドからの家計簿エントリー取得エラー: $e');
        }
      }
    }
    return await _localDb.getAllExpenseEntries();
  }

  /// 特定の日付範囲の家計簿エントリーを取得
  Future<List<ExpenseEntry>> getExpenseEntriesInDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    if (_isCloudSyncEnabled && _cloudDb.isLoggedIn) {
      try {
        return await _cloudDb.getExpenseEntriesInDateRange(startDate, endDate);
      } catch (e) {
        if (kDebugMode) {
          print('クラウドからの日付範囲家計簿エントリー取得エラー: $e');
        }
      }
    }
    return await _localDb.getExpenseEntriesInDateRange(startDate, endDate);
  }

  /// 家計簿エントリーをIDで取得
  Future<ExpenseEntry?> getExpenseEntryById(String id) async {
    if (_isCloudSyncEnabled && _cloudDb.isLoggedIn) {
      try {
        return await _cloudDb.getExpenseEntryById(id);
      } catch (e) {
        if (kDebugMode) {
          print('クラウドからの家計簿エントリー取得エラー: $e');
        }
      }
    }
    return await _localDb.getExpenseEntryById(id);
  }

  /// 家計簿エントリーを更新
  Future<void> updateExpenseEntry(ExpenseEntry entry) async {
    await _localDb.updateExpenseEntry(entry);

    if (_isCloudSyncEnabled && _cloudDb.isLoggedIn) {
      try {
        await _cloudDb.updateExpenseEntry(entry);
      } catch (e) {
        if (kDebugMode) {
          print('クラウドでの家計簿エントリー更新エラー: $e');
        }
      }
    }
  }

  /// 家計簿エントリーを削除
  Future<void> deleteExpenseEntry(String id) async {
    await _localDb.deleteExpenseEntry(id);

    if (_isCloudSyncEnabled && _cloudDb.isLoggedIn) {
      try {
        await _cloudDb.deleteExpenseEntry(id);
      } catch (e) {
        if (kDebugMode) {
          print('クラウドでの家計簿エントリー削除エラー: $e');
        }
      }
    }
  }

  /// 月別の支出合計を取得
  Future<Map<String, double>> getMonthlyExpenseTotal(
    int year,
    int month,
  ) async {
    if (_isCloudSyncEnabled && _cloudDb.isLoggedIn) {
      try {
        return await _cloudDb.getMonthlyExpenseTotal(year, month);
      } catch (e) {
        if (kDebugMode) {
          print('クラウドからの月別支出合計取得エラー: $e');
        }
      }
    }
    return await _localDb.getMonthlyExpenseTotal(year, month);
  }

  /// 家計簿エントリーのリアルタイム変更を監視
  Stream<List<ExpenseEntry>> watchExpenseEntries() {
    if (_isCloudSyncEnabled && _cloudDb.isLoggedIn) {
      return _cloudDb.watchExpenseEntries();
    }
    // ローカルDBの場合は定期的に更新をチェック
    return Stream.periodic(
      Duration(seconds: 1),
    ).asyncMap((_) => getAllExpenseEntries());
  }

  // ================== ユーティリティ ==================

  /// 手動でデータを同期
  Future<void> syncData() async {
    if (_isCloudSyncEnabled && _cloudDb.isLoggedIn) {
      await _syncLocalToCloud();
    }
  }

  /// 同期状態の確認
  bool get isSyncAvailable => _isCloudSyncEnabled && _cloudDb.isLoggedIn;

  /// データベースをクローズ
  Future<void> close() async {
    await _localDb.close();
  }
}
