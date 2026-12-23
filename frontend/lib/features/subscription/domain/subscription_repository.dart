import 'package:subslife/core/repository/repository_snapshot.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';
import 'package:subslife/features/subscription/domain/subscription_draft.dart';

/// サブスクリプションの正本。
///
/// [load] の失敗は [snapshot] にだけ残る。追加・更新・削除の失敗は
/// [snapshot] に残したうえで、例外としても投げる。
abstract interface class SubscriptionRepository {
  RepositorySnapshot<Subscription> get snapshot;

  Stream<RepositorySnapshot<Subscription>> get changes;

  Future<void> load();

  Future<void> add(SubscriptionDraft draft);

  Future<void> update(Subscription original, SubscriptionDraft draft);

  Future<void> delete(String id);

  void clearFailure();
}
