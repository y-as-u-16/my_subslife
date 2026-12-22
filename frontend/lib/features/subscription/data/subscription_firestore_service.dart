import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:subslife/features/subscription/data/subscription_mapper.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';

/// 保存先は `users/{userId}/subscriptions/{id}`。
class SubscriptionFirestoreService {
  const SubscriptionFirestoreService(this._firestore);

  final FirebaseFirestore _firestore;

  void addToBatch(
    WriteBatch batch, {
    required String userId,
    required Iterable<Subscription> subscriptions,
  }) {
    final collection = _firestore
        .collection('users')
        .doc(userId)
        .collection('subscriptions');
    for (final subscription in subscriptions) {
      batch.set(
        collection.doc(subscription.id),
        subscriptionToMap(subscription),
      );
    }
  }
}
