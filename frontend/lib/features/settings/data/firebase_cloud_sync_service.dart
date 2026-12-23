import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:subslife/features/expense/data/expense_firestore_service.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/features/settings/data/cloud_sync_service.dart';
import 'package:subslife/features/subscription/data/subscription_firestore_service.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';

class FirebaseCloudSyncService implements CloudSyncService {
  FirebaseCloudSyncService({
    required FirebaseFirestore firestore,
    required FirebaseAuth auth,
  }) : _firestore = firestore,
       _auth = auth,
       _subscriptions = SubscriptionFirestoreService(firestore),
       _expenses = ExpenseFirestoreService(firestore);

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final SubscriptionFirestoreService _subscriptions;
  final ExpenseFirestoreService _expenses;

  @override
  bool get isSignedIn => _auth.currentUser != null;

  @override
  Future<void> signIn() async {
    try {
      await _auth.signInAnonymously();
    } on Object catch (error) {
      throw Exception('匿名ログインに失敗しました: $error');
    }
    _enableOfflinePersistence();
  }

  @override
  Future<void> upload({
    required List<Subscription> subscriptions,
    required List<ExpenseEntry> expenses,
  }) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) throw Exception('ユーザーがログインしていません');

    final batch = _firestore.batch();
    _subscriptions.addToBatch(
      batch,
      userId: userId,
      subscriptions: subscriptions,
    );
    _expenses.addToBatch(batch, userId: userId, expenses: expenses);
    await batch.commit();
  }

  void _enableOfflinePersistence() {
    try {
      _firestore.settings = const Settings(persistenceEnabled: true);
    } on Object catch (error) {
      // すでに Firestore を使い始めていると設定できないが、同期は続けられる。
      if (kDebugMode) debugPrint('オフライン永続化の設定: $error');
    }
  }
}
