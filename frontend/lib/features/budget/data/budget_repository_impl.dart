import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:subslife/features/budget/domain/budget_repository.dart';
import 'package:subslife/features/budget/domain/budget_settings.dart';

class BudgetRepositoryImpl implements BudgetRepository {
  // 既存の利用者の設定を読むため、キーは変えられない。
  static const _budgetKey = 'monthly_budget';
  static const _notificationKey = 'budget_notification_enabled';
  static const _thresholdKey = 'budget_warning_threshold';

  final _changes = StreamController<void>.broadcast(sync: true);
  BudgetSettings _settings = const BudgetSettings();
  bool _isLoading = false;

  @override
  BudgetSettings get settings => _settings;

  @override
  bool get isLoading => _isLoading;

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<void> load() async {
    _isLoading = true;
    _changes.add(null);
    try {
      final prefs = await SharedPreferences.getInstance();
      // 書き込みに失敗した値も手元の控えには残るので、端末から読み直す。
      await prefs.reload();
      _settings = const BudgetSettings().copyWith(
        monthlyBudget: prefs.getDouble(_budgetKey),
        isNotificationEnabled: prefs.getBool(_notificationKey),
        warningThreshold: prefs.getDouble(_thresholdKey),
      );
    } on Object catch (error) {
      debugPrint('予算設定の読み込みエラー: $error');
    } finally {
      _isLoading = false;
      _changes.add(null);
    }
  }

  @override
  Future<void> setMonthlyBudget(double budget) async {
    if (budget < 0) throw ArgumentError('予算は0以上である必要があります');
    await _save(
      (settings) => settings.copyWith(monthlyBudget: budget),
      write: (prefs) => prefs.setDouble(_budgetKey, budget),
      failureMessage: '予算の設定に失敗しました',
    );
  }

  @override
  Future<void> setNotificationEnabled({required bool isEnabled}) => _save(
    (settings) => settings.copyWith(isNotificationEnabled: isEnabled),
    write: (prefs) => prefs.setBool(_notificationKey, isEnabled),
    failureMessage: '通知設定の変更に失敗しました',
  );

  @override
  Future<void> setWarningThreshold(double threshold) async {
    if (threshold < 0 || threshold > 1) {
      throw ArgumentError('警告閾値は0.0〜1.0の範囲である必要があります');
    }
    await _save(
      (settings) => settings.copyWith(warningThreshold: threshold),
      write: (prefs) => prefs.setDouble(_thresholdKey, threshold),
      failureMessage: '警告閾値の設定に失敗しました',
    );
  }

  Future<void> _save(
    BudgetSettings Function(BudgetSettings settings) apply, {
    required Future<bool> Function(SharedPreferences prefs) write,
    required String failureMessage,
  }) async {
    try {
      final isSaved = await write(await SharedPreferences.getInstance());
      if (!isSaved) throw Exception('端末が保存を受け付けなかった');
    } on Object catch (error) {
      debugPrint('$failureMessage: $error');
      throw Exception(failureMessage);
    }
    // 書き込みを待つ間に別の設定が変わることがあるので、最新の値に当てはめる。
    _settings = apply(_settings);
    _changes.add(null);
  }
}
