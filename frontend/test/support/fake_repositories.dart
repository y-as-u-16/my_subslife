import 'dart:async';

import 'package:subslife/core/repository/repository_snapshot.dart';
import 'package:subslife/features/budget/domain/budget_repository.dart';
import 'package:subslife/features/budget/domain/budget_settings.dart';
import 'package:subslife/features/expense/domain/expense_draft.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/features/expense/domain/expense_repository.dart';
import 'package:subslife/features/settings/domain/cloud_sync_repository.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';
import 'package:subslife/features/subscription/domain/subscription_draft.dart';
import 'package:subslife/features/subscription/domain/subscription_repository.dart';

/// 呼ばれた内容を覚え、[error] を入れると保存に失敗する。
class _FakeStore<T, D> {
  final _changes = StreamController<RepositorySnapshot<T>>.broadcast(
    sync: true,
  );
  RepositorySnapshot<T> _snapshot = RepositorySnapshot();

  final added = <D>[];
  final updated = <(T, D)>[];
  final deletedIds = <String>[];
  int loadCount = 0;
  Object? error;

  /// 入れると、保存はこれが終わるまで待つ。
  Completer<void>? gate;

  RepositorySnapshot<T> get snapshot => _snapshot;

  Stream<RepositorySnapshot<T>> get changes => _changes.stream;

  bool get hasListener => _changes.hasListener;

  void emit({
    List<T> items = const [],
    bool isLoading = false,
    RepositoryFailure? failure,
  }) {
    _snapshot = RepositorySnapshot(
      items: items,
      isLoading: isLoading,
      failure: failure,
    );
    _changes.add(_snapshot);
  }

  void clearFailure() =>
      emit(items: _snapshot.items, isLoading: _snapshot.isLoading);

  Future<void> load() async => loadCount++;

  Future<void> add(D draft) => _write(() => added.add(draft));

  Future<void> update(T original, D draft) =>
      _write(() => updated.add((original, draft)));

  Future<void> delete(String id) => _write(() => deletedIds.add(id));

  Future<void> _write(void Function() record) async {
    await gate?.future;
    final error = this.error;
    if (error != null) throw Exception(error);
    record();
  }
}

class FakeSubscriptionRepository
    extends _FakeStore<Subscription, SubscriptionDraft>
    implements SubscriptionRepository {}

class FakeExpenseRepository extends _FakeStore<ExpenseEntry, ExpenseDraft>
    implements ExpenseRepository {}

class FakeBudgetRepository implements BudgetRepository {
  final _changes = StreamController<void>.broadcast(sync: true);

  Object? error;
  int loadCount = 0;

  @override
  BudgetSettings settings = const BudgetSettings();

  @override
  bool isLoading = false;

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<void> load() async => loadCount++;

  @override
  Future<void> setMonthlyBudget(double budget) =>
      _save(settings.copyWith(monthlyBudget: budget));

  @override
  Future<void> setNotificationEnabled({required bool isEnabled}) =>
      _save(settings.copyWith(isNotificationEnabled: isEnabled));

  @override
  Future<void> setWarningThreshold(double threshold) =>
      _save(settings.copyWith(warningThreshold: threshold));

  Future<void> _save(BudgetSettings next) async {
    final error = this.error;
    if (error != null) throw Exception(error);
    settings = next;
    _changes.add(null);
  }
}

class FakeCloudSyncRepository implements CloudSyncRepository {
  Object? error;
  int syncCount = 0;

  @override
  bool isEnabled = false;

  @override
  bool isSyncAvailable = false;

  @override
  Future<void> initialize() async {}

  // 本物と同じく、有効化に失敗しても保存した設定は変わる。
  @override
  Future<void> setEnabled({required bool isEnabled}) async {
    this.isEnabled = isEnabled;
    _throwIfBroken();
    isSyncAvailable = isEnabled;
  }

  @override
  Future<void> syncNow() async {
    _throwIfBroken();
    syncCount++;
  }

  void _throwIfBroken() {
    final error = this.error;
    if (error != null) throw Exception(error);
  }
}
