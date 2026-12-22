import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';

/// Firestore クラウドデータベースサービス
class CloudDatabaseService {
  static final CloudDatabaseService _instance =
      CloudDatabaseService._internal();
  factory CloudDatabaseService() => _instance;
  CloudDatabaseService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// 現在のユーザーID を取得
  String? get _currentUserId => _auth.currentUser?.uid;

  /// ユーザーのサブスクリプションコレクションへの参照
  CollectionReference get _subscriptionsCollection {
    if (_currentUserId == null) {
      throw Exception('ユーザーがログインしていません');
    }
    return _firestore
        .collection('users')
        .doc(_currentUserId)
        .collection('subscriptions');
  }

  /// ユーザーの家計簿エントリーコレクションへの参照
  CollectionReference get _expensesCollection {
    if (_currentUserId == null) {
      throw Exception('ユーザーがログインしていません');
    }
    return _firestore
        .collection('users')
        .doc(_currentUserId)
        .collection('expense_entries');
  }

  // ================== 認証関連 ==================

  /// 匿名ログイン
  Future<void> signInAnonymously() async {
    try {
      await _auth.signInAnonymously();
    } catch (e) {
      throw Exception('匿名ログインに失敗しました: $e');
    }
  }

  /// ログイン状態の確認
  bool get isLoggedIn => _auth.currentUser != null;

  /// ユーザーID を取得
  String? get currentUserId => _currentUserId;

  // ================== サブスクリプション関連 ==================

  /// サブスクリプションを挿入
  Future<void> insertSubscription(Subscription subscription) async {
    try {
      await _subscriptionsCollection
          .doc(subscription.id)
          .set(subscription.toMap());
    } catch (e) {
      throw Exception('サブスクリプションの保存に失敗しました: $e');
    }
  }

  /// すべてのサブスクリプションを取得
  Future<List<Subscription>> getAllSubscriptions() async {
    try {
      final querySnapshot = await _subscriptionsCollection.get();
      return querySnapshot.docs
          .map(
            (doc) => Subscription.fromJson(doc.data() as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      throw Exception('サブスクリプションの取得に失敗しました: $e');
    }
  }

  /// アクティブなサブスクリプションを取得
  Future<List<Subscription>> getActiveSubscriptions() async {
    try {
      final querySnapshot = await _subscriptionsCollection
          .where('status', isEqualTo: 'active')
          .get();
      return querySnapshot.docs
          .map(
            (doc) => Subscription.fromJson(doc.data() as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      throw Exception('アクティブなサブスクリプションの取得に失敗しました: $e');
    }
  }

  /// サブスクリプションをIDで取得
  Future<Subscription?> getSubscriptionById(String id) async {
    try {
      final doc = await _subscriptionsCollection.doc(id).get();
      if (doc.exists) {
        return Subscription.fromJson(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw Exception('サブスクリプションの取得に失敗しました: $e');
    }
  }

  /// サブスクリプションを更新
  Future<void> updateSubscription(Subscription subscription) async {
    try {
      await _subscriptionsCollection
          .doc(subscription.id)
          .update(subscription.toMap());
    } catch (e) {
      throw Exception('サブスクリプションの更新に失敗しました: $e');
    }
  }

  /// サブスクリプションを削除
  Future<void> deleteSubscription(String id) async {
    try {
      await _subscriptionsCollection.doc(id).delete();
    } catch (e) {
      throw Exception('サブスクリプションの削除に失敗しました: $e');
    }
  }

  /// 特定の日付範囲のサブスクリプション請求を取得
  Future<List<Subscription>> getSubscriptionsInDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      final querySnapshot = await _subscriptionsCollection
          .where(
            'nextBillingDate',
            isGreaterThanOrEqualTo: startDate.toIso8601String(),
          )
          .where(
            'nextBillingDate',
            isLessThanOrEqualTo: endDate.toIso8601String(),
          )
          .where('status', isEqualTo: 'active')
          .get();
      return querySnapshot.docs
          .map(
            (doc) => Subscription.fromJson(doc.data() as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      throw Exception('日付範囲のサブスクリプション取得に失敗しました: $e');
    }
  }

  /// サブスクリプションのリアルタイム変更を監視
  Stream<List<Subscription>> watchSubscriptions() {
    return _subscriptionsCollection.snapshots().map(
      (snapshot) => snapshot.docs
          .map(
            (doc) => Subscription.fromJson(doc.data() as Map<String, dynamic>),
          )
          .toList(),
    );
  }

  // ================== 家計簿エントリー関連 ==================

  /// 家計簿エントリーを挿入
  Future<void> insertExpenseEntry(ExpenseEntry entry) async {
    try {
      await _expensesCollection.doc(entry.id).set(entry.toMap());
    } catch (e) {
      throw Exception('家計簿エントリーの保存に失敗しました: $e');
    }
  }

  /// すべての家計簿エントリーを取得
  Future<List<ExpenseEntry>> getAllExpenseEntries() async {
    try {
      final querySnapshot = await _expensesCollection
          .orderBy('date', descending: true)
          .get();
      return querySnapshot.docs
          .map(
            (doc) => ExpenseEntry.fromJson(doc.data() as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      throw Exception('家計簿エントリーの取得に失敗しました: $e');
    }
  }

  /// 特定の日付範囲の家計簿エントリーを取得
  Future<List<ExpenseEntry>> getExpenseEntriesInDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      final querySnapshot = await _expensesCollection
          .where('date', isGreaterThanOrEqualTo: startDate.toIso8601String())
          .where('date', isLessThanOrEqualTo: endDate.toIso8601String())
          .orderBy('date', descending: true)
          .get();
      return querySnapshot.docs
          .map(
            (doc) => ExpenseEntry.fromJson(doc.data() as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      throw Exception('日付範囲の家計簿エントリー取得に失敗しました: $e');
    }
  }

  /// 家計簿エントリーをIDで取得
  Future<ExpenseEntry?> getExpenseEntryById(String id) async {
    try {
      final doc = await _expensesCollection.doc(id).get();
      if (doc.exists) {
        return ExpenseEntry.fromJson(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw Exception('家計簿エントリーの取得に失敗しました: $e');
    }
  }

  /// 家計簿エントリーを更新
  Future<void> updateExpenseEntry(ExpenseEntry entry) async {
    try {
      await _expensesCollection.doc(entry.id).update(entry.toMap());
    } catch (e) {
      throw Exception('家計簿エントリーの更新に失敗しました: $e');
    }
  }

  /// 家計簿エントリーを削除
  Future<void> deleteExpenseEntry(String id) async {
    try {
      await _expensesCollection.doc(id).delete();
    } catch (e) {
      throw Exception('家計簿エントリーの削除に失敗しました: $e');
    }
  }

  /// 月別の支出合計を取得
  Future<Map<String, double>> getMonthlyExpenseTotal(
    int year,
    int month,
  ) async {
    try {
      final startDate = DateTime(year, month, 1);
      final endDate = DateTime(year, month + 1, 0);

      final querySnapshot = await _expensesCollection
          .where('date', isGreaterThanOrEqualTo: startDate.toIso8601String())
          .where('date', isLessThanOrEqualTo: endDate.toIso8601String())
          .get();

      final result = <String, double>{};
      for (final doc in querySnapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final category = data['category'] as String;
        final amount = (data['amount'] as num).toDouble();
        result[category] = (result[category] ?? 0) + amount;
      }
      return result;
    } catch (e) {
      throw Exception('月別支出合計の取得に失敗しました: $e');
    }
  }

  /// 家計簿エントリーのリアルタイム変更を監視
  Stream<List<ExpenseEntry>> watchExpenseEntries() {
    return _expensesCollection
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) =>
                    ExpenseEntry.fromJson(doc.data() as Map<String, dynamic>),
              )
              .toList(),
        );
  }

  // ================== データ同期関連 ==================

  /// ローカルデータをクラウドに同期
  Future<void> syncLocalToCloud(
    List<Subscription> localSubscriptions,
    List<ExpenseEntry> localExpenses,
  ) async {
    try {
      // バッチ処理で効率的に同期
      final batch = _firestore.batch();

      // サブスクリプションを同期
      for (final subscription in localSubscriptions) {
        final docRef = _subscriptionsCollection.doc(subscription.id);
        batch.set(docRef, subscription.toMap());
      }

      // 家計簿エントリーを同期
      for (final expense in localExpenses) {
        final docRef = _expensesCollection.doc(expense.id);
        batch.set(docRef, expense.toMap());
      }

      await batch.commit();
    } catch (e) {
      throw Exception('データの同期に失敗しました: $e');
    }
  }

  /// オフライン対応の設定
  Future<void> enableOfflinePersistence() async {
    try {
      _firestore.settings = const Settings(persistenceEnabled: true);
    } catch (e) {
      // オフライン永続化が既に有効化されている場合など、エラーを無視
      // 開発中のログとして残す（本番環境では適切なログシステムを使用）
      if (kDebugMode) {
        print('オフライン永続化の設定: $e');
      }
    }
  }
}
