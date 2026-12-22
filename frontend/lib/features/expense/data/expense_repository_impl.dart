import 'package:subslife/core/repository/repository_snapshot.dart';
import 'package:subslife/core/repository/snapshot_store.dart';
import 'package:subslife/core/time/clock.dart';
import 'package:subslife/features/expense/data/expense_sqlite_service.dart';
import 'package:subslife/features/expense/domain/expense_draft.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/features/expense/domain/expense_repository.dart';

class ExpenseRepositoryImpl implements ExpenseRepository {
  ExpenseRepositoryImpl({
    required ExpenseSqliteService service,
    required Clock clock,
    required String Function() generateId,
  }) : _service = service,
       _clock = clock,
       _generateId = generateId;

  final ExpenseSqliteService _service;
  final Clock _clock;
  final String Function() _generateId;
  final _store = SnapshotStore<ExpenseEntry>();

  @override
  RepositorySnapshot<ExpenseEntry> get snapshot => _store.current;

  @override
  Stream<RepositorySnapshot<ExpenseEntry>> get changes => _store.changes;

  @override
  Future<void> load() => _store.load(_service.fetchAll);

  @override
  Future<void> add(ExpenseDraft draft) {
    final expense = ExpenseEntry(
      id: _generateId(),
      amount: draft.amount,
      category: draft.category,
      description: draft.description,
      date: draft.date,
      createdAt: _clock(),
    );
    return _store.write(
      RepositoryOperation.add,
      save: () => _service.insert(expense),
      apply: (items) => [...items, expense],
    );
  }

  @override
  Future<void> update(ExpenseEntry original, ExpenseDraft draft) {
    final expense = original.copyWith(
      amount: draft.amount,
      category: draft.category,
      description: draft.description,
      date: draft.date,
    );
    return _store.write(
      RepositoryOperation.update,
      save: () => _service.update(expense),
      apply: (items) =>
          items.map((item) => item.id == expense.id ? expense : item),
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
}
