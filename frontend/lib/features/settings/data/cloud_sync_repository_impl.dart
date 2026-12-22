import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:subslife/features/expense/data/expense_sqlite_service.dart';
import 'package:subslife/features/settings/data/cloud_sync_service.dart';
import 'package:subslife/features/settings/domain/cloud_sync_repository.dart';
import 'package:subslife/features/subscription/data/subscription_sqlite_service.dart';

class CloudSyncRepositoryImpl implements CloudSyncRepository {
  CloudSyncRepositoryImpl({
    required CloudSyncService cloud,
    required SubscriptionSqliteService subscriptions,
    required ExpenseSqliteService expenses,
  }) : _cloud = cloud,
       _subscriptions = subscriptions,
       _expenses = expenses;

  // 既存の利用者の設定を読むため、キーは変えられない。
  static const _enabledKey = 'cloud_sync_enabled';

  final CloudSyncService _cloud;
  final SubscriptionSqliteService _subscriptions;
  final ExpenseSqliteService _expenses;
  bool _isEnabled = false;

  @override
  bool get isEnabled => _isEnabled;

  @override
  bool get isSyncAvailable => _isEnabled && _cloud.isSignedIn;

  @override
  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _isEnabled = prefs.getBool(_enabledKey) ?? false;
    if (!_isEnabled || _cloud.isSignedIn) return;

    try {
      await _cloud.signIn();
    } on Object catch (error) {
      // ログインできない端末でも、ローカルのデータだけで起動を続ける。
      if (kDebugMode) debugPrint('クラウド初期化エラー: $error');
      await _saveEnabled(false);
    }
  }

  @override
  Future<void> setEnabled({required bool isEnabled}) async {
    await _saveEnabled(isEnabled);
    if (!isEnabled || _cloud.isSignedIn) return;

    try {
      await _cloud.signIn();
    } on Object catch (error) {
      throw Exception('クラウド同期の有効化に失敗しました: $error');
    }
    await syncNow();
  }

  // 送信の失敗を画面に伝えないのは組み替え前からの動き。直すのは別 Issue。
  @override
  Future<void> syncNow() async {
    if (!isSyncAvailable) return;
    try {
      await _cloud.upload(
        subscriptions: await _subscriptions.fetchAll(),
        expenses: await _expenses.fetchAll(),
      );
    } on Object catch (error) {
      if (kDebugMode) debugPrint('ローカルからクラウドへの同期エラー: $error');
    }
  }

  Future<void> _saveEnabled(bool isEnabled) async {
    _isEnabled = isEnabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enabledKey, isEnabled);
  }
}
