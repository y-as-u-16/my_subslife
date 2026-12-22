import 'package:subslife/core/repository/repository_snapshot.dart';
import 'package:subslife/core/repository/snapshot_store.dart';
import 'package:subslife/core/time/clock.dart';
import 'package:subslife/features/subscription/data/subscription_sqlite_service.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';
import 'package:subslife/features/subscription/domain/subscription_draft.dart';
import 'package:subslife/features/subscription/domain/subscription_repository.dart';

class SubscriptionRepositoryImpl implements SubscriptionRepository {
  SubscriptionRepositoryImpl({
    required SubscriptionSqliteService service,
    required Clock clock,
    required String Function() generateId,
  }) : _service = service,
       _clock = clock,
       _generateId = generateId;

  final SubscriptionSqliteService _service;
  final Clock _clock;
  final String Function() _generateId;
  final _store = SnapshotStore<Subscription>();

  @override
  RepositorySnapshot<Subscription> get snapshot => _store.current;

  @override
  Stream<RepositorySnapshot<Subscription>> get changes => _store.changes;

  @override
  Future<void> load() => _store.load(_service.fetchAll);

  @override
  Future<void> add(SubscriptionDraft draft) {
    final now = _clock();
    final subscription = _fromDraft(
      draft,
      id: _generateId(),
      createdAt: now,
      updatedAt: now,
    );
    return _store.write(
      RepositoryOperation.add,
      save: () => _service.insert(subscription),
      apply: (items) => [...items, subscription],
    );
  }

  @override
  Future<void> update(Subscription original, SubscriptionDraft draft) {
    final subscription = _fromDraft(
      draft,
      id: original.id,
      createdAt: original.createdAt,
      updatedAt: _clock(),
    );
    return _store.write(
      RepositoryOperation.update,
      save: () => _service.update(subscription),
      apply: (items) =>
          items.map((item) => item.id == subscription.id ? subscription : item),
    );
  }

  @override
  Future<void> delete(String id) => _store.write(
    RepositoryOperation.delete,
    save: () => _service.delete(id),
    apply: (items) => items.where((item) => item.id != id),
  );

  @override
  void clearFailure() => _store.clearFailure();

  Subscription _fromDraft(
    SubscriptionDraft draft, {
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) => Subscription(
    id: id,
    name: draft.name,
    price: draft.price,
    billingCycle: draft.billingCycle,
    customCycleDays: draft.customCycleDays,
    startDate: draft.startDate,
    nextBillingDate: draft.nextBillingDate,
    category: draft.category,
    status: draft.status,
    memo: draft.memo,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}
